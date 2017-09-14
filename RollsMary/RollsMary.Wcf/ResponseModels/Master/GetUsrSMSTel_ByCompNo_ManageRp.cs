using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
	[DataContract]
	public class GetUsrSMSTel_ByCompNo_ManageRp : BaseRp {
		[DataMember]
		public List<GetUsrSMSTel_ByCompNo_ManageResult> wLst { get; set; }
	}
}