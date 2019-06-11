using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class WriteCustTelebetLogRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public char? pShift { get; set; }

        [DataMember]
        public DateTime pCurDateTime { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustomerID { get; set; }

        [DataMember]
        public long pSessionID { get; set; }

        [DataMember]
        public long pRollTranID { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public char? pRequestStatus { get; set; }

        [DataMember]
        public char? pRollingStatus { get; set; }

        [DataMember]
        public string pResponse { get; set; }

        [DataMember]
        public decimal? pRolling { get; set; }

        [DataMember]
        public string pExtNo { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pOperateType { get; set; }

        [DataMember]
        public char? pCallBackStatus { get; set; }

        [DataMember]
        public string pCreditType { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }

        [DataMember]
        public string pTelSMS { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public char? pInProgress { get; set; }

        [DataMember]
        public DateTime? pActivationDt { get; set; }

        [DataMember]
        public long? pReservationRid { get; set; }

        [DataMember]
        public decimal pTelbCreditAvaliable { get; set; }
        [DataMember]
        public string pTelbCreditType { get; set; }
        [DataMember]
        public string pTelbCashType { get; set; }
        [DataMember]
        public string pTelbNotifyAgent { get; set; }
        [DataMember]
        public decimal pTelbBPlayRatio { get; set; }
        [DataMember]
        public string pRemark { get; set; }
        [DataMember]
        public string pIsAddCapital { get; set; }
        [DataMember]
        public string pIsVoiceCall { get; set; }
    }
}
