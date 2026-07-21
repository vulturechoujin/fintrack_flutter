from __future__ import annotations

from datetime import date, datetime, time
from decimal import Decimal
from uuid import UUID

from pydantic import BaseModel, ConfigDict
#App account schema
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

#Bank account schema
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

#Transaction schema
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

#Statement schema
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

#Category Summary
class CategorySummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    appAccountId:str | None = None
    category: str | None = None
    total: Decimal | None = Decimal("0.00")
    numTransactions: int | None = Decimal("0.00")
    monthOverMonthChange:Decimal | None = Decimal("0.00")
    @classmethod
    def from_json(cls, data: dict) -> "CategorySummary":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")

#Notification schema
class Notification(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    notificationId: UUID | None = None
    appAccountId: UUID | None = None
    notificationType: UUID | None = None
    notificationTitle: str | None = None
    notificationMessage: str | None = None
    notificationIsRead: bool | None = None
    notificationCreatedAt: datetime | None = None

    @classmethod
    def from_json(cls, data: dict) -> "Notification":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")
#goal schema

class Goal(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    goalId: UUID | None = None
    appAccountId: UUID | None = None
    goalName: str | None = None
    targetAmount: Decimal = Decimal("0.00")
    currentAmount: Decimal = Decimal("0.00")
    targetDate: date | None = None
    levelImportance: int | None = None
    goalCreatedAt: datetime | None = None

    @classmethod
    def from_json(cls, data: dict) -> "Goal":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")

class Insight(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    insightId: UUID | None = None
    appAccountId: UUID | None = None
    category: str | None = None
    insightContent: str|None = None
    insightCreatedAt: datetime | None = None

    @classmethod
    def from_json(cls, data: dict) -> "Goal":
        return cls.model_validate(data)

    def to_json(self) -> dict:
        return self.model_dump(mode="json")
