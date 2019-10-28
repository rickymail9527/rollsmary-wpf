using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class EOperateSettleProcessRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long? pOperateTranRID { get; set; }

        [DataMember]
        public DateTime? pSettleDate { get; set; }

        [DataMember]
        public string pIsSettle { get; set; }

        [DataMember]
        public string pIsReGen { get; set; }

        [DataMember]
        public string pIsDelete { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public int pDefaultMainCompNo { get; set; }

        [DataMember]
        public DateTime pCurSettleDate { get; set; }

        [DataMember]
        public char pSettleShift { get; set; }

        [DataMember]
        public int pCompNoMain { get; set; }

        [DataMember]
        public string pPeriodCodeIn { get; set; }

        [DataMember]
        public DateTime? pShiftDate { get; set; }

        [DataMember]
        public char? pShift { get; set; }

        [DataMember]
        public string pIsBPlayCutOff { get; set; }

        [DataMember]
        public string pIsAdminMode { get; set; }
    }
}
