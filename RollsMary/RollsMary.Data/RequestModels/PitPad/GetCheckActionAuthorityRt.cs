using RollsMary.Share.Models;
using System;
using System.ComponentModel;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCheckActionAuthorityRt : BaseRt {
        private DateTime _pUpd = DateTime.UtcNow.AddHours(8);

        [DataMember]
        public string pFunctionCd { get; set; }

        [DataMember]
        public string pActionCode { get; set; }

        [DataMember]
        public string pCardActionCode { get; set; }

        [DataMember]
        public string pUserDefActionCode { get; set; }

        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        public DateTime? pUpd { get { return _pUpd; } set { _pUpd = value == null ? DateTime.UtcNow.AddHours(8) : (DateTime)value; } }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        [DefaultValue(0)]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        [DefaultValue('N')]
        public char pAuth { get; set; }

        [DataMember]
        public string pMachineName { get; set; }

        [DataMember]
        public string pActionAgentCodeIn { get; set; }

        [DataMember]
        public string pLoginID { get; set; }
    }
}