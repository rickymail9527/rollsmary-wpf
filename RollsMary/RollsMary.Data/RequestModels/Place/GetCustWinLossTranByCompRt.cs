using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCustWinLossTranByCompRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        //[DataMember]
        //public string pPlaceExcludeLineGrp { get; set; }
    }
}