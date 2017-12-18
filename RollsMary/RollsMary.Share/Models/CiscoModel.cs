using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class CiscoModel {
        private string __status = "1000";
        private string __statusHistory = "";
        private List<TelAgentModel> __telNoList = new List<TelAgentModel>();
        private DateTime? __latestUpdateStatusTime = null;
        private DateTime? __createTime = DateTime.Now;

        public string Guid { get; set; }
        public string TargetAgentCodeIn { get; set; }
        public string AgentCodeIn { get; set; }
        public string AgentCode { get; set; }
        public string AgentName { get; set; }
        public string AgentIVR { get; set; }
        public string CountryCode { get; set; }
        public string TelNo { get; set; }
        public string TelExt { get; set; }
        public List<TelAgentModel> TelAgentList { get { return __telNoList; } set { __telNoList = value; } }
        public string Status { get { return __status; } set { __status = value; } }
        public DateTime? LatestUpdateStatusTime { get { return __latestUpdateStatusTime; } set { __latestUpdateStatusTime = value; } }
        public DateTime? CreateTime { get { return __createTime; } set { __createTime = value; } }
        public string StatusHistory { get { return __statusHistory; } set { __statusHistory = value; } }
        /// <summary>
        /// eApiAuthTran RowID
        /// </summary>
        public long RequestID { get; set; }
    };

    public class TelAgentModel {
        public string AgentCodeIn { get; set; }
        public string CountryCode { get; set; }
        public string TelNo { get; set; }
    }
}