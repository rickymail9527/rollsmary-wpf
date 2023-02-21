using RollsMary.Data.DataContext.WebApiContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class SetAgentUpdateRt : BaseListRt {
		[DataMember]
		public List<GetAgent_ByKeyResult> pAgentLstData { get; set; }
		

	}
}
