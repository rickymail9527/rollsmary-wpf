using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetUsrSMSGroupSet_TelbRp : BaseRp {
		[DataMember]
		public List<GetUsrSMSGroupSet_TelbResult> wLst { get; set; }
	}
}