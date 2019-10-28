using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {

	[DataContract]
	public class SetProcessCustExternalRollRp : BaseListRp {

		[DataMember]
		public List<SetProcessCustExternalRollResult> wLst { get; set; }

	}
}