using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetShiftUser_PlaceFollowRt : BaseListRt {

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public long pRejectUseID { get; set; }

        [DataMember]
        public DateTime pSetDateTime { get; set; }
    }
}