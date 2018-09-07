using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Operate {

    [DataContract]
    public class GetOperateAgentCustomerRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}