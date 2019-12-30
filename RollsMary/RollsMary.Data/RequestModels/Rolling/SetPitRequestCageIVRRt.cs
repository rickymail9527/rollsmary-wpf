using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetPitRequestCageIVRRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pRequestRID { get; set; }

        [DataMember]
        public string pIVR { get; set; }

        [DataMember]
        public string pSettleUUID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
