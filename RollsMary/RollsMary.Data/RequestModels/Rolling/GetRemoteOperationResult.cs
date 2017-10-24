using RollsMary.Share.Global.Constants;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public partial class GetRemoteOperationResult {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string wTypeName { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wCompName { get; set; }

        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public string wRequestUpdByName { get; set; }

        [DataMember]
        public string wRequestDtStr { get; set; }

        [DataMember]
        public bool wIsNeededAddCapital { get; set; }

        [DataMember]
        public string wType { get; set; }

        [DataMember]
        public int wCnt { get; set; }

        [DataMember]
        public string wAgentCodeWithCardCode { get; set; }

        public string wAgentCodeWithCardCode_G {
            get {
                return wAgentCode + wCardCode + (wIsCustomer ? "(客)" : "");
            }
        }

        [DataMember]
        public string wStatusStr { get; set; }

        public string wStatusStr_G {
            get {
                return wStatus == "A" ? "新增" : wStatus == "T" ? "已執行" : "";
            }
        }

        [DataMember]
        public string wRollAmtStr { get; set; }

        public string wRollAmtStr_G {
            get {
                return (wRollAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wMarkerAmtStr { get; set; }

        public string wMarkerAmtStr_G {
            get {
                return (wMarkerAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wCommAmtStr { get; set; }

        public string wCommAmtStr_G {
            get {
                return (wCommAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wStoreMarkerAmtStr { get; set; }

        public string wStoreMarkerAmtStr_G {
            get {
                return (wStoreMarkerAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wChipAmtStr { get; set; }

        public string wChipAmtStr_G {
            get {
                return (wChipAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wCashAmtStr { get; set; }

        public string wCashAmtStr_G {
            get {
                return (wCashAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wCapitalAmtStr { get; set; }

        public string wCapitalAmtStr_G {
            get {
                return (wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wIOUAmtStr { get; set; }

        public string wIOUAmtStr_G {
            get {
                return (wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wCIOUAmtStr { get; set; }

        public string wCIOUAmtStr_G {
            get {
                return (wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wActionUser { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wLocation { get; set; }

        [DataMember]
        public string wTableCodeIn { get; set; }

        [DataMember]
        public string wTableName { get; set; }

        [DataMember]
        public bool wIsAddCaptial { get; set; }

        [DataMember]
        public decimal wRollAmt { get; set; }

        [DataMember]
        public decimal wMarkerAmt { get; set; }

        [DataMember]
        public decimal wStoreMarkerAmt { get; set; }

        [DataMember]
        public decimal wChipAmt { get; set; }

        [DataMember]
        public decimal wCashAmt { get; set; }

        [DataMember]
        public decimal wCapitalAmt { get; set; }

        [DataMember]
        public decimal wIOUAmt { get; set; }

        [DataMember]
        public decimal wCIOUAmt { get; set; }

        [DataMember]
        public string wIOURefNo { get; set; }

        [DataMember]
        public string wCardCode { get; set; }

        [DataMember]
        public string wChipAgentCode { get; set; }

        [DataMember]
        public string wAuthPerson { get; set; }

        [DataMember]
        public string wAuthPersonName { get; set; }

        [DataMember]
        public bool wIsIVR { get; set; }

        [DataMember]
        public bool wIsCustomer { get; set; }

        [DataMember]
        public decimal wCommAmt { get; set; }

        public void Init() {
            wAgentCodeWithCardCode = wAgentCodeWithCardCode_G;
            wStatusStr = wStatusStr_G;
            wRollAmtStr = wRollAmtStr_G;
            wMarkerAmtStr = wMarkerAmtStr_G;
            wCommAmtStr = wCommAmtStr_G;
            wStoreMarkerAmtStr = wStoreMarkerAmtStr_G;
            wChipAmtStr = wChipAmtStr_G;
            wCashAmtStr = wCashAmtStr_G;
            wCapitalAmtStr = wCapitalAmtStr_G;
            wIOUAmtStr = wIOUAmtStr_G;
            wCIOUAmtStr = wCIOUAmtStr_G;
        }
    }
}