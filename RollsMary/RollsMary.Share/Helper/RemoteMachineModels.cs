using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Helper {

    public class RemoteMachineModels {

        private enum ENUM_REMOTE_MACHINE_ACTION_TYPE {
            Rolling = 0,
            StoreChip,
            StoreMarker
        }

        public class ActionResult : WsMsg {

            public string wUpdByName { get; set; }

            public ActionResult() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();
                this.wUpdByName = "";
            }
        }

        public class ActResult : WsMsg {

            public string wResultSet { get; set; }

            public ActResult() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();
            }
        }

        public class ParamsBase {
            //public string pVersion { get; set; }
            //public string pType { get; set; }
        }

        public class ActStoreChipParams : ParamsBase {

            public string pAgentCode { get; set; }

            public string pActionCode { get; set; }

            public int pCompNo { get; set; }

            public decimal pChipAmt { get; set; }

            public bool pIsCustomer { get; set; }

            public ActStoreChipParams() {
                pAgentCode = "";
                pActionCode = "";
                pCompNo = -1;
                pChipAmt = 0;
                pIsCustomer = true;
            }
        }

        public class ActStoreMarkerParams : ParamsBase {

            public string pAgentCode { get; set; }

            public string pActionCode { get; set; }

            public int pCompNo { get; set; }

            public decimal pStoreMarkerAmt { get; set; }

            public bool pIsCustomer { get; set; }

            public ActStoreMarkerParams() {
                pAgentCode = "";
                pActionCode = "";
                pCompNo = -1;
                pStoreMarkerAmt = 0;
                pIsCustomer = true;
            }
        }

        public class ActRollParams : ParamsBase {

            public string pAgentCode { get; set; }

            public string pActionCode { get; set; }

            public int pCompNo { get; set; }

            public bool pIsAddCaptial { get; set; }

            public decimal pRollAmt { get; set; }

            public decimal pMarkerAmt { get; set; }

            public decimal pStoreMarkerAmt { get; set; }

            public decimal pChipAmt { get; set; }

            public decimal pCashAmt { get; set; }

            public decimal pCapitalAmt { get; set; }

            public decimal pIOUAmt { get; set; }

            public decimal pCIOUAmt { get; set; }

            public string pIOURefNo { get; set; }

            public bool pIsIVR { get; set; }

            public bool pIsCustomer { get; set; }

            public string pCardCode { get; set; }

            public string pChipAgentCode { get; set; }

            public ActRollParams() {
                pAgentCode = "";
                pActionCode = "";
                pCompNo = -1;
                pIsAddCaptial = false;
                pRollAmt = 0;
                pMarkerAmt = 0;
                pStoreMarkerAmt = 0;
                pChipAmt = 0;
                pCashAmt = 0;
                pCapitalAmt = 0;
                pIOUAmt = 0;
                pCIOUAmt = 0;
                pIOURefNo = "";
                pIsIVR = false;
                pIsCustomer = true;
                pCardCode = "";
                pChipAgentCode = "";
            }
        }

        public class RM_Staff : WsMsg {

            public string RowID { get; set; }

            //User Info
            public string wStaffID { get; set; }

            public string wStaffName { get; set; }

            //Device Info
            public string wDeviceID { get; set; }

            public int wCompNo { get; set; }

            public string wCompName { get; set; }

            public string wSessionToken { get; set; }

            //Table info list
            public List<TableInfo> wTableList { get; set; }

            public RM_Staff() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();

                this.RowID = "";

                this.wStaffID = "";
                this.wStaffName = "";

                this.wDeviceID = "";
                this.wCompNo = 0;
                this.wCompName = "";

                this.wSessionToken = "";
            }
        }

        public class VersionInfo : WsMsg {

            public string wVersion { get; set; }

            public VersionInfo() {
                this.Reset();
            }

            public void Reset() {
                this.wVersion = "";

                base.Reset();
            }
        }

        public class TableInfo {

            public string wName { get; set; }

            public string wTableCodeIn { get; set; }

            public TableInfo() {
                this.Reset();
            }

            public void Reset() {
                this.wName = "";
                this.wTableCodeIn = "";
            }
        }

        public class AgentInfo {

            public string wAgentCode { get; set; }

            public string wAgentCodeIn { get; set; }

            public string wCardCode { get; set; }

            public string wName { get; set; }

            public decimal wOutStandingAmt { get; set; }

            public decimal wCageDailyAmt { get; set; }

            public decimal wCageMthAmt { get; set; }

            public string wType { get; set; }

            public string wIVRExist { get; set; }

            private string _typeName = "";

            public string wTypeName {
                get {
                    return wType == "AGENT" ? Lang.txtAuthIndentityAgent : wType == "AUTH" ? Lang.global_fnNewAuthorize : "";
                }
                set {
                    _typeName = value;
                }
            }

            private string _cageDailyAmtStr = "";

            public string wCageDailyAmtStr {
                get {
                    return (wCageDailyAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
                set {
                    _cageDailyAmtStr = value;
                }
            }

            private string _cageMthAmt = "";

            public string wCageMthAmtStr {
                get {
                    return (wCageMthAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
                set {
                    _cageMthAmt = value;
                }
            }

            public AgentInfo() {
                this.Reset();
            }

            public void Reset() {
                this.wAgentCode = "";
                this.wAgentCodeIn = "";
                this.wCardCode = "";
                this.wName = "";
                this.wType = "";

                this.wOutStandingAmt = 0;
                this.wCageDailyAmt = 0;
                this.wCageMthAmt = 0;
            }
        }

        public class Agent {

            public string wAgentCode { get; set; }

            public string wAgentCodeIn { get; set; }

            public string wCardCode { get; set; }

            public string wName { get; set; }

            public decimal wOutStandingAmt { get; set; }

            public decimal wCageDailyAmt { get; set; }

            public decimal wCageMthAmt { get; set; }

            public string wType { get; set; }

            public string wIVRExist { get; set; }

            private string _typeName = "";

            public string wTypeName {
                get {
                    return wType == "AGENT" ? Lang.txtAuthIndentityAgent : wType == "AUTH" ? Lang.global_fnNewAuthorize : "";
                }
                set {
                    _typeName = value;
                }
            }

            private string _outStandingAmt = "";

            public string wOutStandingAmtStr {
                get {
                    return (wOutStandingAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
                set {
                    _outStandingAmt = value;
                }
            }

            private string _cageDailyAmtStr = "";

            public string wCageDailyAmtStr {
                get {
                    return (wCageDailyAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
                set {
                    _cageDailyAmtStr = value;
                }
            }

            private string _cageMthAmt = "";

            public string wCageMthAmtStr {
                get {
                    return (wCageMthAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
                set {
                    _cageMthAmt = value;
                }
            }

            public Agent() {
                this.Reset();
            }

            public void Reset() {
                this.wAgentCode = "";
                this.wAgentCodeIn = "";
                this.wCardCode = "";
                this.wName = "";
                this.wType = "";

                this.wOutStandingAmt = 0;
                this.wCageDailyAmt = 0;
                this.wCageMthAmt = 0;
            }
        }

        public class AgentInfoBasic : WsMsg {

            public string wAgentCode { get; set; }

            public string wName { get; set; }

            public string wStatus { get; set; }

            public AgentInfoBasic() {
                this.Reset();
            }

            public override void Reset() {
                this.wAgentCode = "";
                this.wName = "";
                this.wStatus = "";
                base.Reset();
            }
        }

        public class AgentInfoList : WsMsg {

            public List<AgentInfo> wList { get; set; }

            public List<TableInfo> wTableList { get; set; }

            public AgentInfoList() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();

                wList = new List<AgentInfo>();
                wTableList = new List<TableInfo>();
            }
        }

        public class AgentList : WsMsg {

            public List<Agent> wList { get; set; }

            public AgentList() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();

                wList = new List<Agent>();
            }
        }

        //public class LocationList : WsMsg {
        //    public List<vwCountry> wList { get; set; }

        //    public override void Reset() {
        //        base.Reset();

        //        wList = new List<vwCountry>();
        //    }
        //}

        public class MarkerList : WsMsg {

            public List<Marker> wList { get; set; }

            public decimal wTotalAmt {
                get {
                    return wList.Sum(s => s.wAmt);
                }
            }

            public string wTotalAmtStr {
                get {
                    return (wTotalAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
            }

            public MarkerList() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();

                wList = new List<Marker>();
            }
        }

        public class Marker {

            public string wRefNo { get; set; }

            public decimal wAmt { get; set; }

            private DateTime? _curDateTime = null;

            public DateTime wCurDateTime {
                set {
                    _curDateTime = value;
                }
            }

            public string wAmtStr {
                get {
                    return (wAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
            }

            public string wDateStr {
                get {
                    return _curDateTime == null ? "" : ((DateTime)_curDateTime).ToString(ConstantString.STR_DATEMINUTE);
                }
            }

            public Marker() {
                this.Reset();
            }

            public void Reset() {
                this.wRefNo = "";
                this.wAmt = 0;
                this.wCurDateTime = DateTime.UtcNow.AddHours(8);
            }
        }

        public class RemoteActionDataDisplay : ActionData {
            public long RowID { get; set; }
            public string wTypeName { get; set; }
            public string wAgentCode { get; set; }
            public string wCompName { get; set; }
            public string wStatus { get; set; }
            public string wRequestUpdByName { get; set; }

            public string wRequestUsrId { get; set; }

            public string wRequestDtStr { get; set; }
            public bool wIsNeededAddCapital { get; set; }
            public string wType { get; set; }

            public string wAgentCodeWithCardCode {
                get {
                    return wAgentCode + wCardCode + (wIsCustomer ? "(客)" : "");
                }
            }

            public string wStatusStr {
                get {
                    return wStatus == "A" ? Lang.action_INSERT_type : wStatus == "T" ? Lang.txtAlready + Lang.txtOperation : "";
                }
            }

            public string wRollAmtStr {
                get {
                    return (wRollAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wMarkerAmtStr {
                get {
                    return (wMarkerAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wCommAmtStr {
                get {
                    return (wCommAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wStoreMarkerAmtStr {
                get {
                    return (wStoreMarkerAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wChipAmtStr {
                get {
                    return (wChipAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wCashAmtStr {
                get {
                    return (wCashAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wCapitalAmtStr {
                get {
                    return (wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wIOUAmtStr {
                get {
                    return (wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }

            public string wCIOUAmtStr {
                get {
                    return (wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT);
                }
            }
        }

        public class ActionData {

            public string wAgentCodeIn { get; set; }

            public string wActionUser { get; set; }

            public int wCompNo { get; set; }

            public string wLocation { get; set; }

            public string wTableCodeIn { get; set; }

            public string wTableName { get; set; }

            public bool wIsAddCaptial { get; set; }

            public decimal wRollAmt { get; set; }

            public decimal wMarkerAmt { get; set; }

            public decimal wStoreMarkerAmt { get; set; }

            public decimal wChipAmt { get; set; }

            public decimal wCashAmt { get; set; }

            public decimal wCapitalAmt { get; set; }

            public decimal wIOUAmt { get; set; }

            public decimal wCIOUAmt { get; set; }

            public string wIOURefNo { get; set; }

            public string wCardCode { get; set; }

            public string wChipAgentCode { get; set; }

            public string wAuthPerson { get; set; }

            public string wAuthPersonName { get; set; }

            public bool wIsIVR { get; set; }

            public bool wIsCustomer { get; set; }

            public decimal wCommAmt { get; set; }

            public ActionData() {
            }
        }

        [DataContract]
        public class PrefixData {

            [DataMember(Name = "isSuccess", IsRequired = true)]
            public String isSuccess;

            [DataMember(Name = "message", IsRequired = true)]
            public String message;

            [DataMember(Name = "prefix", IsRequired = true)]
            public String prefix;

            [DataMember(Name = "staffNo", IsRequired = true)]
            public String staffNo;
        }

        //public class RollingOperation : eRemoteOperation {
        //    public vwRollTranDtl wRollTranDtl { get; set; }
        //    public string wCashAmtStr {
        //        get {
        //            return ((wRollTranDtl.wCashAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.tenk;
        //        }
        //    }

        //    public RollingOperation() {
        //        wRollTranDtl = new vwRollTranDtl();
        //    }
        //}

        public class RollingResult : WsMsg {

            public DateTime wRollDateTime { get; set; }

            public string wRemark { get; set; }

            public string wName { get; set; }

            public string wAgentCode { get; set; }

            public string wUpdByName { get; set; }

            public decimal wRolling { get; set; }

            public decimal wMthBal { get; set; }

            public decimal wDailyBal { get; set; }

            public string wDateStr {
                get {
                    return wRollDateTime.ToString(ConstantString.STR_DATEMINUTE);
                }
            }

            public string wRollingStr {
                get {
                    return (wRolling / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
            }

            public string wMthBalStr {
                get {
                    return (wMthBal / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
            }

            public string wDailyBalStr {
                get {
                    return (wDailyBal / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                }
            }

            public RollingResult() {
                this.Reset();
            }

            public override void Reset() {
                base.Reset();

                this.wRollDateTime = DateTime.UtcNow.AddHours(8);
                this.wRemark = "";
                this.wName = "";
                this.wAgentCode = "";

                this.wRolling = 0;
                this.wMthBal = 0;
                this.wDailyBal = 0;
            }
        }
    }
}