using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetAllShiftUser_PlaceRt : BaseListRt {

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public DateTime pSetDateTime { get; set; }
    }
}