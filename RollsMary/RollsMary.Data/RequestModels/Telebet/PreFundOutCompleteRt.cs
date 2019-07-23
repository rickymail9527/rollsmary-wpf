using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class PreFundOutCompleteRt : BaseRt {
        [DataMember]
        public long pSessionID { get; set; }

        [DataMember]

        public string pGuid { get; set; }
    }
}
