using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class Telb_SetAgentPasswordRt : BaseRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pOldWebPassword { get; set; }

		[DataMember]
		public string pNewWebPassword { get; set; }
	}
}
