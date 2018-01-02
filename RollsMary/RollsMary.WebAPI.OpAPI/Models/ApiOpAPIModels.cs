using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.OpAPI.Models {

    // 1.1	Get GetOpsCustBlackListInfo
    public class OPAPI_GetOpsCustBlackListInfo : WsMsg {

        public string CustName { get; set; }
        public byte[] Photo { get; set; }
        ///// <summary>
        ///// 客人列表
        ///// </summary>
        //public List<OPAPI_GetOpsCustBlackList> CustList { get; set; }
        ///// <summary>
        ///// 圖列表
        ///// </summary>
        //public List<OPAPI_GetOpsCustPhoto> PhotoList { get; set; }
        ///// <summary>
        ///// 投注記錄
        ///// </summary>
        //public List<OPAPI_GetOpsBetTran> BetTranList { get; set; }

        public OPAPI_GetOpsCustBlackListInfo() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    public class OPAPI_GetOpsCustBlackList {
        public string AgentCodeIn { get; set; }
        public string AgentDisplay { get; set; }
        public long CustomerID { get; set; }
        public string CustCName { get; set; }
        public string IsFromParam { get; set; }
        public string NickName { get; set; }
    }

    public class OPAPI_GetOpsCustPhoto {
        public byte[] Photo { get; set; }
    }

    public class OPAPI_GetOpsBetTran {
        /// <summary>
        /// #1
        /// </summary>
        public int Index { get; set; }
        /// <summary>
        /// YTA000112
        /// </summary>
        public string RefNo { get; set; }
        /// <summary>
        /// 本金
        /// </summary>
        public decimal? Capital { get; set; }
        /// <summary>
        /// 日期
        /// </summary>
        public DateTime Date { get; set; }
        /// <summary>
        /// 本金
        /// </summary>
        public decimal? WinLoss { get; set; }
        /// <summary>
        /// 轉碼
        /// </summary>
        public decimal? Rolling { get; set; }

        /// <summary>
        /// 成數
        /// </summary>
        public decimal? Multiply { get; set; }

        /// <summary>
        /// 佔成
        /// </summary>
        public string OccupiedRatio { get; set; }



    }

    /// <summary>
    /// 1.2 GetInvoiceInfo
    /// </summary>
    public class OPAPI_GetInvoiceInfo : WsMsg {
        public string RefNo { get; set; }
        public string CustName { get; set; }
        public long? CustNo { get; set; }

    }

    [DataContract]
    public class ListRt //: BaseRt 
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string CustName { get; set; }
    }


}