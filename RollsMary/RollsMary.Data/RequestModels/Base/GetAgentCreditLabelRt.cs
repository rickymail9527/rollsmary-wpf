using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentCreditLabelRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}