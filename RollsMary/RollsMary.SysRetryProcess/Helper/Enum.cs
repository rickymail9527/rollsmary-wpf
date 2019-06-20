namespace RollsMary.SysRetryProcess.Helper {

    public enum ENUM_API_NAME {
        SetPlaceQuitRollTran,
        ERollTranRecordInsertXML,
        SetRollingTranDtl,
        OP_SetExt_EOperateSettleProcess,
        OP_SetExt_EOPTranDtlSection,
        BindingOperateRefNo
    }

    public enum LogSourceType {
        SvcStart,
        Error,
        DbError,
        StartTimer,
        SysRetryProcessCount,
        SysRetryProcessRecord,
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