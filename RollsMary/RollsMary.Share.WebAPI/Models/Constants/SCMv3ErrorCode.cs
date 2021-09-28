namespace RollsMary.Share.WebAPI.Models.Constants {
    public enum SCMv3ErrorCode : int {
        NoError = 0,
        SystemFailed = 999,
        ERR_REQUIRED_ATTR_MISSING = 1000,
        ERR_CUST_NOT_FOUND = 4003,
        ERR_AGENT_NOT_FOUND = 4004,
        ERR_REGION_LIMITATION = 4005,
        ERR_ECITYPLAYTYPE_NOT_FOUND = 4011,
        ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT = 4013

    }
}