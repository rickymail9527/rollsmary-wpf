namespace RollsMary.Wcf.Data.Helpers {

    /// <summary>
    /// 系统消息
    /// </summary>
    public enum SysMsgType {
        ERROR,
        WARNING
    }

    public enum PasswordType {
        DIGITAL,
        CHAR
    }

    /// <summary>
    /// 执行 sp 后的返回的消息值
    /// </summary>
    public enum ResultMsg {
        OK,
        err_RECORD_EXIST,

        /// <summary>
        /// 傳入函數中的參數有錯誤
        /// </summary>
        err_PARAMETER_ERROR,

        err_RECORD_NOT_FOUND,
        err_SYSTEM_ERROR,
        err_AUTHENTICATION_FAILED,
        err_TOKEN_INVALID
    }

    public enum CheckStatus {
        FAIL,
        PASS
    }

    public enum IsShow {
        Y,
        N
    }

    public enum SortType {
        DEFAULT
    }

    public enum CompGroup {
        SUNCITY,
        TAIWAN,
        CENTRAL
    }

    public enum RecOperate {
        Del = 1,
        Ins = 2,
        Upd = 3
    }
}