-- 2026-12-20 v1.1: Anchor days remaining to the observation date. Return NULL when expiration is disabled or unknown.
--checks policies on SQL server logins which may not enforce AD polices
--See CIS 16 Account Monitoring and Control
--Select SQL Server accounts showing password policies in effect
SELECT SL.name AS LoginName 
      ,LOGINPROPERTY (SL.name, 'PasswordLastSetTime') AS PasswordLastSetTime 
      ,LOGINPROPERTY (SL.name, 'DaysUntilExpiration') AS DaysUntilExpiration 
      ,CASE WHEN SL.is_expiration_checked = 1 AND D.days_left >= 0
            THEN DATEADD(day, D.days_left, CONVERT(date, GETDATE()))
        END AS PasswordExpiration 
      ,SL.is_policy_checked AS IsPolicyChecked 
      ,LOGINPROPERTY (SL.name, 'IsExpired') AS IsExpired 
      ,LOGINPROPERTY (SL.name, 'IsMustChange') AS IsMustChange 
      ,LOGINPROPERTY (SL.name, 'IsLocked') AS IsLocked 
      ,LOGINPROPERTY (SL.name, 'LockoutTime') AS LockoutTime 
      ,LOGINPROPERTY (SL.name, 'BadPasswordCount') AS BadPasswordCount 
      ,LOGINPROPERTY (SL.name, 'BadPasswordTime') AS BadPasswordTime 
      ,LOGINPROPERTY (SL.name, 'HistoryLength') AS HistoryLength 
	  ,is_expiration_checked AS WillExpire
FROM sys.sql_logins AS SL
CROSS APPLY (VALUES (CONVERT(int, LOGINPROPERTY(SL.name, 'DaysUntilExpiration')))) AS D(days_left) 
ORDER BY LOGINPROPERTY (SL.name, 'PasswordLastSetTime') DESC
