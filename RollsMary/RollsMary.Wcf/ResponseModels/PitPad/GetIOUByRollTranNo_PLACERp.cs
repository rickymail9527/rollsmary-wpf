using RollsMary.Data.DataContext.PitPadContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.PitPad {
	[DataContract]
	public class GetIOUByRollTranNo_PLACERp : BaseListRp {

		[DataMember]
		public List<GetIOUByRollTranNo_PLACEResult> wLst { get; set; }
	}
}