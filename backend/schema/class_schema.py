from __future__ import annotations

from datetime import date, datetime
from decimal import Decimal
from uuid import UUID

from pydantic import BaseModel, ConfigDict

class AppAccount(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    appAccountId: UUID| None = None
    displayName: str | None = None
    googleAccountId: str | None = None
    profilePicture: str | None = None

    createdAt: datetime | None = None
    lastLoginDate: date | None = None
    linkedAt: datetime | None = None

    googleRefreshTokenEncrypted: str | None = None
    googleAccessTokenEncrypted: str | None = None

    isDeleted: bool = False

    @classmethod
    def from_json(cls, data: dict) -> "AppAccount":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")


class BankAccount(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    bankAccountId: UUID | None = None
    appAccountId: UUID | None = None

    accountName: str | None = None
    accountNumber: str | None = None

    balance: Decimal = Decimal("0.00")

    @classmethod
    def from_json(cls, data: dict) -> "BankAccount":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")


class Transaction(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    transactionId: UUID | None = None
    bankAccountId: UUID | None = None
    appAccountId: UUID | None = None
    transferAmount: float |None =  None
    currency: str = "SGD"

    transferDate: date |None = None

    merchantDescription: str | None = None
    category: str | None = None

    @classmethod
    def from_json(cls, data: dict) -> "Transaction":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")


class Statement(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    statementId: UUID
    bankAccountId: UUID

    statementStartDate: date | None = None
    statementEndDate: date | None = None

    openingBalance: Decimal | None = None
    closingBalance: Decimal | None = None

    fileName: str | None = None
    uploadedAt: datetime | None = None

    @classmethod
    def from_json(cls, data: dict) -> "Statement":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")


class CategorySummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    appAccountId:str
    category: str
    total: Decimal
    numTransactions: int
    monthOverMonthChange:int | None = 0.0
    @classmethod
    def from_json(cls, data: dict) -> "CategorySummary":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")