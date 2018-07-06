using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class UpdateTelebetExtNoRt : BaseRt {

        [DataMember]
        public string pTelbCustId { get; set; }

        [DataMember]
        public long? pRollTranID { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTelSMS { get; set; }
        [DataMember]
        public long? pUpdBy { get; set; }
    }
}
