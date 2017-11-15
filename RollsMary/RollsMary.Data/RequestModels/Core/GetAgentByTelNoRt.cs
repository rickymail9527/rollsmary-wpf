using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetAgentByTelNoRt : BaseRt {

        [DataMember]
        public string pTelNo { get; set; }

        [DataMember]
        public string pCountryCode { get; set; }
    }
}