using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTranForRoveRefNoRt : BaseListRt {

        [DataMember]
        public DateTime? pCurDateFrom { get; set; }

        [DataMember]
        public DateTime? pCurDateTo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pBorrower { get; set; }



    }
}
