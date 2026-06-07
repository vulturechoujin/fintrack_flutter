from datetime import date,datetime
def progress_in_percentage(currentAmount,targetAmount):
    return currentAmount/targetAmount
def estimate_required_savings(targetAmount,currentSaved,deadline:date):
    today = date.today()
    delta = deadline-today
    months_left = date.month
    remainings = currentSaved - targetAmount
    required_monthly = remainings/months_left
    return required_monthly
def assess_goal_health(monthly_savings,monthly_income):
    saving_ratio = round(monthly_savings/monthly_income,2)
    if(saving_ratio<0.1):
        return {"result":"poor"}
    elif(0.1<=saving_ratio<0.3):
        return {"result":"fair"}
    elif(0.3<=saving_ratio<0.6):
        return {"result":"good"}
    else:
        return {"result":"exellent"}
