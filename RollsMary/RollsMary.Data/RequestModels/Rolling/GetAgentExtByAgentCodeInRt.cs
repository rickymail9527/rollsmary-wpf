using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Rolling {
	[DataContract]
	public class GetAgentExtByAgentCodeInRt : BaseRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }
	}
}
