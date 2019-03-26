using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Base {
	public class GetAgentPointAndCommByYearMthRp : BaseListRp {

		[DataMember]
		public List<GetAgentPointAndCommByYearMthResult> wLst { get; set; }
	}
}