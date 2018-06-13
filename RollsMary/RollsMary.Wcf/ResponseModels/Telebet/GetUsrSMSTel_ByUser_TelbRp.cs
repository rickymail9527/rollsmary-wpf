using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetUsrSMSTel_ByUser_TelbRp : BaseRp {
		[DataMember]
		public List<GetUsrSMSTel_ByUser_TelbResult> wLst { get; set; }
	}
}