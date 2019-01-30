using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentContactMethodLstByAgentRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
		[DataMember]
		public string pLangCd { get; set; }
		[DataMember]
		public int? pPageSize { get; set; }
		[DataMember]
		public int? pPageNum { get; set; }
		
	}
}