using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class CiscoModel {
        private string __status = "1000";
        private string __statusHistory = "";
        private List<TelAgentModel> __telNoList = new List<TelAgentModel>();
        private DateTime? __latestUpdateStatusTime = null;
        private DateTime? __createTime = DateTime.Now;
        private bool __isWaitingIVR = false;

        public bool IsWaitingIVR { get { return __isWaitingIVR; } set { __isWaitingIVR = value; } }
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
        public string Status {
            get { return __status; }
            set {
                __status = value;
                if (IsWaitingIVR) {
                    if (value == "1200"       //已接通客戶
                        || value == "0006"    //戶主認証密碼核對失敗
                        || value == "0007"    //戶主認証密碼成功
                        || value == "2000"    //戶主認証密碼輸入錯誤3次
                        || value == "0002"    //等待核對戶主認証密碼輸入
                        || value == "0003"    //等待修改戶主認証密碼輸入
                        || value == "0005"    //戶主認証密碼修改成功  
                        || value == "0015"    //更改認証密碼-- 更改成功
                        )

                        IsWaitingIVR = false;
                }
            }
        }
        public DateTime? LatestUpdateStatusTime { get { return __latestUpdateStatusTime; } set { __latestUpdateStatusTime = value; } }
        public DateTime? CreateTime { get { return __createTime; } set { __createTime = value; } }
        public string StatusHistory { get { return __statusHistory; } set { __statusHistory = value; } }
        /// <summary>
        /// eApiAuthTran RowID
        /// </summary>
        public long RequestID { get; set; }

        private bool __IsPassReset = false;
        public bool IsPassReset { get { return __IsPassReset; } set { __IsPassReset = value; } }

        private bool __IsAppSIP = false;
        public bool IsAppSIP { get { return __IsAppSIP; } set { __IsAppSIP = value; } }

        private string __AppCode;
        public string AppCode { get { return __AppCode; } set { __AppCode = value; } }
    };

    public class TelAgentModel {
        public string AgentCodeIn { get; set; }
        public string CountryCode { get; set; }
        public string TelNo { get; set; }
    }
}