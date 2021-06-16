namespace RollsMary.Share.Models {

    public class RoleFunctionModel {
        public string wParentCd { get; set; }

        public string wFunctionCd { get; set; }

        public string wNamespace { get; set; }

        public string wActionType { get; set; }

        public string wDllName { get; set; }

        public System.Nullable<int> wSort { get; set; }

        public char wChkStaffCard { get; set; }

        public char wChkActionCode { get; set; }

        public char wChkAuthStaffCard { get; set; }

        public char wChkAuthActionCode { get; set; }

        public char wChkIVR { get; set; }

        public char wIsKeepLog { get; set; }

        public System.Nullable<long> wRoleRid { get; set; }

        public System.Nullable<int> wCompNo { get; set; }

        public string bCageCodeIn { get; set; }

        public string wRoleCd { get; set; }

        public char wStatus { get; set; }

        public System.Nullable<long> wCrtBy { get; set; }

        public System.Nullable<System.DateTime> wCrtDt { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public char wReqAgentLock { get; set; }
    }
}