using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

	[DataContract]
	public class SetProcessCustExternalRollRp : BaseListRp {

		[DataMember]
		public List<SetProcessCustExternalRollResult> wLst { get; set; }

	}
}