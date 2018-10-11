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
        public long row_id { get; set; }
        public long follow_by { get; set; }
        public string follow_by_name { get; set; }
        public string to_site_code { get; set; }
        public string to_site_name { get; set; }
        public string to_location { get; set; }
        public string to_location_name { get; set; }
        public System.DateTime date { get; set; }
        public int shift { get; set; }
        public string shift_name { get; set; }
        public string shift_short_name { get; set; }
        public System.DateTime start_date_time { get; set; }
        public System.DateTime end_date_time { get; set; }
        public string work_notification { get; set; }
        public string on_duty_flag { get; set; }
        public string status { get; set; }
        public string status_name { get; set; }
        public string duty_location { get; set; }
        public string duty_site_code { get; set; }
        public string duty_location_name { get; set; }
        public string duty_site_name { get; set; }
        public System.DateTime? on_duty_date_time { get; set; }
        public System.DateTime? off_duty_date_time { get; set; }
        public string last_reject_type { get; set; }
        public string last_reject_reason { get; set; }

    }

    public class OPAPI_GetOpStaffLocationMovementInfoList : WsMsg {
        public List<OPAPI_GetOpStaffLocationMovementInfo> data { get; set; }
    }

    public class OPAPI_GetOpStaffLocationMovementInfo {
        public long? staff_location_movement_rid { get; set; }
        public long? follow_staff_rid { get; set; }
        public long? follow_by { get; set; }
        public DateTime? cur_date_time { get; set; }
        public string duty_location { get; set; }
        public string duty_site_code { get; set; }
        public string duty_location_org { get; set; }
        public string duty_sitecode_org { get; set; }
        public string duty_location_name { get; set; }
        public string duty_site_name { get; set; }
        public string duty_location_org_name { get; set; }
        public string duty_site_org_name { get; set; }
    }

    public class OPAPI_GetOperateTranFollowList : WsMsg {
        public List<OPAPI_GetOperateTranFollow> data { get; set; }
    }

    public class OPAPI_GetOperateTranFollow {
        public long? operate_tran_follow_rid { get; set; }
        public string type { get; set; }
        public long? follow_staff_rid { get; set; }
        public long? follow_group_id { get; set; }
        public string follow_type { get; set; }
        public string status { get; set; }
        public string ref_no { get; set; }
        public string is_operate_closed { get; set; }
        public string duty_location { get; set; }
        public string duty_site_code { get; set; }
        public string duty_location_name { get; set; }
        public string duty_site_name { get; set; }
        public string agent_code_in { get; set; }
        public string cust_nick_name { get; set; }
        public decimal? win_loss { get; set; }
        public decimal? rolling { get; set; }
        public string agent_code_display { get; set; }
        public string agent_cname { get; set; }
    }
}