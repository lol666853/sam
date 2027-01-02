"""Store dashboard for the existing PostgreSQL course tables."""
import os
from decimal import Decimal, InvalidOperation
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import Column, Integer, Numeric, String, create_engine, select, text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import DeclarativeBase, Session


class Base(DeclarativeBase):
    pass


# Only map columns needed for writes. PostgreSQL supplies timestamps.
class Product(Base):
    __tablename__ = "products"
    id = Column(Integer, primary_key=True)
    name = Column(String)
    category = Column(String)
    price = Column(Numeric)
    stock = Column(Integer)


class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer)
    product_id = Column(Integer)
    quantity = Column(Integer)
    status = Column(String)


def get_engine():
    load_dotenv(Path(__file__).with_name(".env"))
    url = os.getenv("DATABASE_URL", "").strip()
    if not url:
        raise SystemExit("Set DATABASE_URL in .env beside dashboard.py.")
    try:
        engine = create_engine(url, pool_pre_ping=True, connect_args={"connect_timeout": 5})
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return engine
    except (SQLAlchemyError, ImportError, ValueError, TypeError):
        raise SystemExit("Cannot connect. Check PostgreSQL, DATABASE_URL and dependencies.") from None


def store_report(engine):
    with engine.connect() as conn:
        counts = conn.execute(text("""
            SELECT (SELECT COUNT(*) FROM users), (SELECT COUNT(*) FROM products),
                   (SELECT COUNT(*) FROM orders)
        """)).one()
        catalog = conn.execute(text("""
            SELECT p.name, p.price, p.stock, COALESCE(SUM(p.price * o.quantity), 0)
            FROM products p LEFT JOIN orders o ON o.product_id = p.id
            GROUP BY p.id, p.name, p.price, p.stock ORDER BY p.name, p.id
        """)).all()
        top = conn.execute(text("""
            SELECT u.email, SUM(o.quantity) AS items
            FROM users u JOIN orders o ON o.user_id = u.id
            GROUP BY u.id, u.email ORDER BY items DESC, u.email LIMIT 3
        """)).all()
        inactive = conn.scalars(text("""
            SELECT u.email FROM users u LEFT JOIN orders o ON o.user_id = u.id
            WHERE o.id IS NULL ORDER BY u.email
        """)).all()

    print("\n=== Store Dashboard ===")
    print("Users: {} | Products: {} | Orders: {}".format(*counts))
    print("\nCatalog (revenue uses current prices and all order statuses)")
    for name, price, stock, revenue in catalog:
        print(f"  {name:<25} ${price:>9,.2f}   stock {stock:>5}   revenue ${revenue:,.2f}")
    print("\nTop customers")
    for email, items in top:
        print(f"  {email} - {items} item{'s' if items != 1 else ''}")
    print("\nLow stock (under 10)")
    low = [f"{name} ({stock})" for name, _, stock, _ in catalog if stock < 10]
    print("  " + ("\n  ".join(low) or "None"))
    print("\nUsers without orders")
    print("  " + ("\n  ".join(inactive) or "None"))


def add_product(engine, name, category, price, stock):
    name, category = name.strip(), category.strip()
    if not name or not category:
        raise ValueError("Name and category are required.")
    try:
        price = Decimal(str(price))
    except InvalidOperation:
        raise ValueError("Enter a numeric price.") from None
    if not price.is_finite() or price < 0 or type(stock) is not int or stock < 0:
        raise ValueError("Use a nonnegative price and whole-number stock.")
    with Session(engine) as session, session.begin():
        if session.scalar(select(Product.id).where(Product.name == name)) is not None:
            raise ValueError("Product name already exists. Choose a distinct name.")
        product = Product(name=name, category=category, price=price, stock=stock)
        session.add(product)
        session.flush()
        return product.id


def place_order(engine, email, product_name, quantity):
    if type(quantity) is not int or quantity <= 0:
        raise ValueError("Quantity must be a positive integer.")
    with Session(engine) as session, session.begin():
        uid = session.scalar(text("SELECT id FROM users WHERE email = :email"),
                             {"email": email.strip()})
        if uid is None:
            raise ValueError("User email not found.")
        # Lock until commit so competing orders cannot spend the same stock.
        query = select(Product).where(Product.name == product_name.strip()).with_for_update()
        matches = session.scalars(query).all()
        if not matches:
            raise ValueError("Product not found.")
        if len(matches) > 1:
            raise ValueError("Multiple products share that name. Resolve duplicates first.")
        product = matches[0]
        if product.stock < quantity:
            raise ValueError(f"Insufficient stock. Available units: {product.stock}.")
        product.stock -= quantity
        session.flush()
        order = Order(user_id=uid, product_id=product.id, quantity=quantity, status="pending")
        session.add(order)
        session.flush()
        return order.id


def main():
    engine = get_engine()
    try:
        store_report(engine)
        while True:
            choice = input("\n1 Add product | 2 Place order | 3 Refresh | 0 Exit > ").strip()
            try:
                if choice == "0":
                    break
                if choice == "1":
                    pid = add_product(engine, input("Name: "), input("Category: "),
                                      input("Price: "), int(input("Stock: ")))
                    print(f"Added product #{pid}.")
                elif choice == "2":
                    oid = place_order(engine, input("User email: "), input("Product name: "),
                                      int(input("Quantity: ")))
                    print(f"Placed order #{oid}.")
                elif choice == "3":
                    store_report(engine)
                else:
                    print("Choose 0, 1, 2 or 3.")
            except ValueError as error:
                print(error)
            except SQLAlchemyError:
                print("Database error. Check the connection and table constraints.")
    except SQLAlchemyError:
        raise SystemExit("Report unavailable. Check the course tables and connection.") from None
    except (KeyboardInterrupt, EOFError):
        print()
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
