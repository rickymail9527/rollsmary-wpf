namespace RollsMary.Queue.Helper {

    public enum ENUM_API_NAME {
        insertMAgent,
        updateMAgent,
        sms,
        sms_internal,
        member_cash_deposit,
        UOAppInsUsr,
        agent_card,
        agent_credit_adj,
        updateAccountType,
        RollTranInOut,
        RollTranInOut_Assist,
        updateAgentPhoto,
        insertAgentPhoto,
        updateMemberCard,
        updateCreditTranShare,
        updateForeignExpType_FromCRM,
        vInsRollTranDtl,
        vUpdRollTranDtl,
        vUpdRollTran,
        vInsChipTranI,
        vInsChipTranB,
        vInsIOUTran,
        vInsExpTran,
        UOAppAgent,
        SUNAppAgent,
        updateExpense,
        OP_PUSH_NOTIFICATION,
        rollPotentialAgent,
        CALI_API,
        CALI_API_IOUTran,
        CALI_API_SpecialIOUTran,
        CALI_API_RollTranDtl,
        CALI_API_RollTran,
        CALI_API_CustWinLossTran,
        CALI_API_Expense,
        CALI_API_ExpTran,
        CALI_API_Agent,
        CALI_API_Agent_SPA,//Stored Proce Insert
        CALI_API_Customer_SPA,//Stored Proce
        CALI_API_Customer,
        CALI_API_CustomerPhoto_SPA,
        CALI_API_CustomerPhoto,
        CALI_API_ChipTran,
        CALI_API_CapitalTran,
        CALI_API_SettlePeriod,
        CALI_API_CompShift,
        CALI_API_PlaceShift,
        SMART_API,
        sms_ResetShadowPw,
        sms_ResetAgentWebPw,
        sms_TelbRequest,
        CENTROID_API,
        sms_sunpeople,
        sms_sunsms,
        OpsTotalWinLossRollingToOpsMan,
        AgentStatusChangeSMS,
        OpTeleBetMonitoringSMSToOpsMan,
        SUNERP_API_FundInBPlayInfo,
        SUNERP_API_SCMv3_ResetPassword,
        OperateCustWinDoubleSMSToOpsMan,
        SFAPPS_API_AgentMessage
    }

    public enum LogSourceType {
        SvcStart,
        Error,
        DbError,
        StartTimer,
        QueueCount,
        QueueRecord,
        ApiResult,
        TestLog,
        MappingError
    }

    public enum ApiLogStatus {

        /// <summary>
        /// Open
        /// </summary>
        O,

        /// <summary>
        /// Completed
        /// </summary>
        C
    }

    public enum LogType {
        Trace,
        Debug,
        Info,
        Warn,
        Error,
        Fatal
    }
}