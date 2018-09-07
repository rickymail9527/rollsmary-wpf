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

    public class OperateTableHisList : WsMsg {
        public List<OperateTableHis> data { get; set; }
        public OperateTableHisList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<OperateTableHis>();
        }
    }

    public class OperateTableHis {
        public long row_id { get; set; }

        public long operate_tran_rid { get; set; }

        public System.DateTime cur_datetime { get; set; }

        public string table_name { get; set; }

        public string table_limit { get; set; }

        public string table_amt { get; set; }

        public decimal winloss { get; set; }

        public decimal rolling { get; set; }

        public long update_by { get; set; }

        public System.DateTime update_datetime { get; set; }

        public char status { get; set; }

        public string update_by_cname { get; set; }
    }

    public class OPAPI_GetOpFollowStaffInfoList : WsMsg {
        public List<OPAPI_GetOpFollowStaffInfo> data { get; set; }
        public OPAPI_GetOpFollowStaffInfoList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<OPAPI_GetOpFollowStaffInfo>();
        }
    }

    public class OPAPI_GetOpFollowStaffInfo {
        public long RowID { get; set; }
        public long FollowBy { get; set; }
        public System.DateTime Date { get; set; }
        public int Shift { get; set; }
        public string ShiftName { get; set; }
        public string ShiftShortName { get; set; }
        public System.DateTime StartDateTime { get; set; }
        public System.DateTime EndDateTime { get; set; }
        public string Status { get; set; }
        public string DutyLocation { get; set; }
        public string DutySiteCode { get; set; }
        public string DutyLocationName { get; set; }
        public string DutySiteCodeName { get; set; }
        public System.DateTime OnDutyDateTime { get; set; }
        public System.DateTime OffDutyDateTime { get; set; }
        public string LastRejectReason { get; set; }

    }
}