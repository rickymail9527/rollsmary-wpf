using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Telebet {

    [DataContract]
    public class GetTelebetCommSetRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
    }
}
