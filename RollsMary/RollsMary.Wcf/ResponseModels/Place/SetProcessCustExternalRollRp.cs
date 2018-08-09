using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

	[DataContract]
	public class SetProcessCustExternalRollRp : BaseListRp {

		[DataMember]
		public List<SetProcessCustExternalRollResult> wLst { get; set; }

	}
}