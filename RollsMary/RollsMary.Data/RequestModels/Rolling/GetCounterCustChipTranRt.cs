using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterCustChipTranRt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public System.DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}