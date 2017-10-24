using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentContactMethodRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }		
	}
}