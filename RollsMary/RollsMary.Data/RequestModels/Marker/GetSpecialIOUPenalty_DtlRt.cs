using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetSpecialIOUPenalty_DtlRt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pGenerateDate { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pCutOffDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pShowDisable { get; set; }

        [DataMember]
        public string pShowRemainPenalty { get; set; }

        [DataMember]
        public string pShowLineGrp { get; set; }

        [DataMember]
        public string pPreview { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string pMType { get; set; }
    }
}