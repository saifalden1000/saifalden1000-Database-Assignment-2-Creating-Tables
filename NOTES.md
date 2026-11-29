# BidNile Assignment — Notes

## 1. Schemas and Tables

We divided the database into four schemas:

- **Identity:** Country, City, Member, Wallet.
  - Stores country, city, member, and wallet information.

- **Operations:** Warehouse, Employee, Item, ItemPhoto.
  - Manages warehouses, employees, listed items, and item photos.

- **Catalogue:** Category.
  - Stores item categories and their hierarchy.

- **Sales:** Auction, Bid.
  - Handles auctions and bidding operations.

We created the Marketing schema in Task 3.12 and transferred AuctionFollower into it to separate engagement data from sales data.

## 2. Relationships

- **1:1:** Member and Wallet. Each member has one wallet, and each wallet belongs to one member. We used a UNIQUE constraint on Wallet.MemberId.

- **1:N:** Country and City, City and Member, Warehouse and Employee, Item and Auction, Auction and Bid. We used foreign keys to represent these relationships.

- **M:N:** Member and Auction through Bid and AuctionFollower. Both tables connect members and auctions.

- **Recursive:** Member invites another Member through InvitedByMemberId. Category also has a parent category through ParentCategoryCode.

- **Circular:** Employee works in a Warehouse, while a Warehouse is managed by an Employee. We used foreign keys in both tables.

- **Weak Entity:** ItemPhoto depends on Item. We used a composite primary key consisting of ItemId and PhotoPosition.

## 3. Data Type Choices

- **GUID for Members:** The mobile application generates globally unique member IDs before sending requests to the server.

- **BIGINT for Bids:** The expected number of bids will exceed the maximum value of INT (2,147,483,647).

- **FLOAT for GPS:** GPS coordinates are approximate measurements and may contain many decimal places.

- **DECIMAL for Money:** Monetary values require exact precision and should not have floating-point rounding errors.

- **DATETIMEOFFSET for Auctions:** Members operate in different time zones: Cairo (+02:00), Riyadh (+03:00), and Dubai (+04:00). DATETIMEOFFSET preserves the time-zone offset.

## 4. Circular Relationship

The circular relationship cannot be established completely when creating the two tables because each table references the other.

We created both tables first, then added the foreign keys using ALTER TABLE after both tables existed.

## 5. Data Entry Order

We entered the data in the following order:

1. Country
2. City
3. Member
4. Wallet
5. Warehouse
6. Employee
7. Category
8. Item
9. ItemPhoto
10. Auction
11. Bid
12. AuctionFollower

This order ensures that referenced records are available before dependent records are added.

Warehouse managers were assigned after employees were imported.

Foreign keys were temporarily removed during bulk data import and restored after correcting the CityId references.

## 6. Errors in Tasks 3.6 and 3.11

**Task 3.6 — Changing MaxItems to SMALLINT**

SQL Server returned an error because the existing CHECK constraint was attached to MaxItems.

We fixed it by:
1. Dropping CK_Warehouse_MaxItems.
2. Changing MaxItems to SMALLINT NOT NULL.
3. Recreating CK_Warehouse_MaxItems with the condition MaxItems > 0.

**Task 3.11 — Dropping IsVerified**

SQL Server could not drop IsVerified because a default constraint was attached to it.

We fixed it by:
1. Adding VerifiedAt as DATETIME2(3) NULL.
2. Dropping DF_Member_IsVerified.
3. Dropping the IsVerified column.

## 7. Product Except Self — Hand Trace

Input:

[1, 2, 3, 4]

| Index | Number | Prefix | Suffix | Result |
|---|---:|---:|---:|---:|
| 0 | 1 | 1 | 24 | 24 |
| 1 | 2 | 1 | 12 | 12 |
| 2 | 3 | 2 | 4 | 8 |
| 3 | 4 | 6 | 1 | 6 |

Output:

[24, 12, 8, 6]

The first solution uses prefix and suffix arrays with O(n) time and O(n) extra space.

The optimized solution uses the output array to store prefix products and a single suffix variable, achieving O(n) time and O(1) extra space, excluding the output array.