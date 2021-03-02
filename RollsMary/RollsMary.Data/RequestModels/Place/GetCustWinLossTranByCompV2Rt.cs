using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustWinLossTranByCompV2Rt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pPlaceExcludeLineGrp { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pCustomerName { get; set; }
    }
}
