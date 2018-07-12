using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.OpWS.Models {
    public class OP_Staff : Op_WsMsg {
        public string wUsrRid { get; set; }

        public string wLoginName { get; set; }

        public string wDisplayName { get; set; }

        public string wTitle { get; set; }

        public string wSessionToken { get; set; }

        public int wCompNo { get; set; }

        public string wLineGrp { get; set; }

        public string wCageCodeIn { get; set; }

        public string wRoleCd { get; set; }

        public string wActionCode { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wType { get; set; }

        public List<OP_Comp> wCompList { get; set; }

    }

    public class OP_UsrSummary : Op_WsMsg {

        public decimal wCompWinLoss { get; set; }

        public decimal wCustWinLoss { get; set; }

        public string wCompWinLossStr {
            get {
                return ((wCompWinLoss > 0) ? Lang.txtUp : Lang.txtDown) + ((decimal)Math.Abs(wCompWinLoss) / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentName { get; set; }

        public OP_UsrSummary() {
            this.Reset();
        }

        public override void Reset() {
            wCompWinLoss = 0;
            wCustWinLoss = 0;
            wAgentCodeIn = "";
            wAgentCode = "";
            wAgentName = "";

            base.Reset();
        }

    }


    public class OP_TranForBid : Op_WsMsg {

    }

    public class OP_TranForBidList : Op_WsMsg {
        public List<OP_TranForBid> wList;

        public bool wIsLoadHistory { get; set; }

        public OP_TranForBidList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wList = new List<OP_TranForBid>();
        }
    }

    public class OP_CustBetHistoryList : Op_WsMsg {

    }

    public class OP_OperateTranDtlPhotoList : Op_WsMsg {
        public List<OP_OperateTranDtlPhoto> wList;

        public OP_OperateTranDtlPhotoList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wList = new List<OP_OperateTranDtlPhoto>();
        }
    }

    public class OP_OperateTranDtlPhoto {
        public long RowID { get; set; }
        public long wOperateTranDtlRID { get; set; }
        public int wSeqNo { get; set; }
        public string wStatus { get; set; }
        public int wGameSet { get; set; }
        public string wTableName { get; set; }
    }

    public class OP_OperateTranDtlPhotoDataList : Op_WsMsg {
        public List<OP_OperateTranDtlPhotoData> wList;

        public OP_OperateTranDtlPhotoDataList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wList = new List<OP_OperateTranDtlPhotoData>();
        }
    }

    public class OP_OperateTranDtlPhotoData {
        public string wData { get; set; }
    }

    public class OP_RouteListRequestData {
        public string wUserId { get; set; }
        public string wPassword { get; set; }
    }

    [DataContract]
    public class OP_RouteHist {

        [DataMember]
        public string wGameDay { get; set; }

        [DataMember]
        public string wGunterLogin { get; set; }

        [DataMember]
        public string wRouteURL { get; set; }

        [DataMember]
        public string wTableNo { get; set; }

        [DataMember]
        public string wTableNoStr {
            get {
                return wTableNo.PadLeft(6, '0');
            }
        }

        [DataMember]
        public string wGameSet { get; set; }

        [DataMember]
        public DateTime wFirstGameTranDate { get; set; }

        [DataMember]
        public string wFirstGameTranDateStr {
            get {
                return (wFirstGameTranDate == null) ? "" : ((DateTime)wFirstGameTranDate).ToString("yy-MM-dd HH:mm");
            }
        }

        [DataMember]
        public DateTime wLastGameTranDate { get; set; }

        [DataMember]
        public string wLastGameTranDateStr {
            get {
                return (wLastGameTranDate == null) ? "" : ((DateTime)wLastGameTranDate).ToString("yy-MM-dd HH:mm");
            }
        }

        [DataMember]
        public decimal wWinAmt { get; set; }

        [DataMember]
        public string wWinAmtStr {
            get {
                return ((wWinAmt > 0) ? Lang.txtUp : Lang.txtDown) + ((decimal)Math.Abs(wWinAmt) / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }
    }

    public class OP_RouteList : Op_WsMsg {

        public List<OP_RouteHist> wRecords { get; set; }

        public int m_type { get; set; }

        public string server_version { get; set; }

        public int wSessionID { get; set; }

        public object wSessionToken { get; set; }

        public OP_RouteList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wRecords = new List<OP_RouteHist>();
        }
    }

    public class OP_TranList : Op_WsMsg {
        //public List<spqGetOperateAppDataListResult> wList;

        //public decimal wCompRealWinLossHKD { get; set; }

        //public string wCompRealWinLossHKDStr {
        //    get {
        //        return ((wCompRealWinLossHKD > 0) ? Lang.receive : Lang.give) + ((decimal)Math.Abs(wCompRealWinLossHKD) / 10000).ToString("#,##0.####") + Lang.tenk;
        //    }
        //}

        //public decimal wCompRollingHKD { get; set; }

        //public string wCompRollingHKDStr {
        //    get {
        //        return ((decimal)wCompRollingHKD / 10000).ToString("#,##0.####") + Lang.tenk;
        //    }
        //}

        //public OP_TranList() {
        //    this.Reset();
        //}

        //public override void Reset() {
        //    base.Reset();
        //    this.wList = new List<spqGetOperateAppDataListResult>();
        //}
    }

    public class OP_ActionUpdateReadStatusResult : Op_WsMsg {

        public override void Reset() {
            base.Reset();
        }
    }

    public class OP_ActionTranBidResult : Op_WsMsg {

        public decimal wResultRatio { get; set; }

        public string wResultRatioStr { get; set; }

        public decimal wRemainRatio { get; set; }

        public string wRemainRatioStr { get; set; }

        public OP_ActionTranBidResult() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            wResultRatio = 0;
            wRemainRatio = 0;
        }
    }

    public class OP_CapitalList : Op_WsMsg {

    }

    public class OP_NotificationList : Op_WsMsg {

    }


    public class OP_Comp {

        public long wCompNo { get; set; }

        public string wName { get; set; }
    }

    public class OP_CompList : Op_WsMsg {
        public List<OP_Comp> wList;

        public override void Reset() {
            base.Reset();
            this.wList = new List<OP_Comp>();
        }
    }

    public class OP_TranDtl : Op_WsMsg {

        public Int64 RowID { get; set; }

        public DateTime? wDateTime { get; set; }

        public string wDateTimeStr {
            get {
                return (wDateTime == null) ? "" : ((DateTime)wDateTime).ToString("yyyy-MM-dd HH:mm");
            }
        }

        public string wOperateTranRID { get; set; }

        public string wRefNo { get; set; }

        public string wSeqNo { get; set; }

        public decimal wCapital { get; set; }

        public string wCapitalStr {
            get {
                return ((decimal)wCapital / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }

        public decimal wRolling { get; set; }

        public string wRollingStr {
            get {
                return ((decimal)wRolling / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }

        public decimal wWinLoss { get; set; }

        public string wWinLossStr {
            get {
                return ((decimal)wWinLoss / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }

        public decimal wAmount { get; set; }

        public string wAmountsStr {
            get {
                return ((decimal)wAmount / 10000).ToString("#,##0.####") + Lang.tenk;
            }
        }

        public decimal wCapitalFxRate { get; set; }

        public decimal wCustFxRate { get; set; }

        public string wAgentCodeIn { get; set; }

        public OP_TranDtl() {
            this.Reset();
        }

        public override void Reset() {
            RowID = 0;
            wDateTime = DateTime.UtcNow.AddHours(8);
            wCapital = 0;
            wAmount = 0;
            wRolling = 0;
            wWinLoss = 0;

            wCapitalFxRate = 0;
            wCustFxRate = 0;

            wAgentCodeIn = "";

            base.Reset();
        }
    }

    public class OP_TranDtlList : Op_WsMsg {
        public List<OP_TranDtl> wList;

        public OP_TranDtlList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wList = new List<OP_TranDtl>();
        }
    }

    public class OP_MarqueeMsg : Op_WsMsg {
        public string wMessage;

        public OP_MarqueeMsg() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wMessage = "";
        }
    }

    public class OP_CompCreditList : Op_WsMsg {

    }

    public class OP_ValidateLoginInfoMsg : Op_WsMsg {
        public string wRemainCreditStr { get; set; }
    }
}