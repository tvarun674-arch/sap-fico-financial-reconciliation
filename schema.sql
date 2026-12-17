create table if not exists cases(id integer primary key,
cost_centre integer not null check(cost_centre>=0),
debit integer not null check(debit>=0),
credit integer not null check(credit>=0),
cash_receipt integer not null check(cash_receipt>=0),
bank_deposit integer not null check(bank_deposit>=0),
budget integer not null check(budget>=0),
expense integer not null check(expense>=0));
create table if not exists changes(stamp text, case_id int, action text, payload text);
create trigger if not exists log_insert after insert on cases
begin
  insert into changes values(datetime('now'),new.id,'insert',json_array(new.cost_centre,new.debit,new.credit,new.cash_receipt,new.bank_deposit,new.budget,new.expense));
end;
create trigger if not exists log_update after update on cases
begin
  insert into changes values(datetime('now'),new.id,'update',json_array(new.cost_centre,new.debit,new.credit,new.cash_receipt,new.bank_deposit,new.budget,new.expense));
end;
create view if not exists report as
select *,debit-credit imbalance,bank_deposit-cash_receipt bank_delta,
sum(expense-budget) over(partition by cost_centre) centre_variance,
case when debit<>credit then 'Unbalanced' when cash_receipt<>bank_deposit then 'Investigate' else 'Cleared' end status from cases;
