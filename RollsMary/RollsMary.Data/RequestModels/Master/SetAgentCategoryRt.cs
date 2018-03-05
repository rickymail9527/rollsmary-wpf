using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetAgentCategoryRt : BaseListRt {

		[DataMember]
		public List<GetAgentCategoryLstResult> pAgentCategoryLst { get; set; }
	}
}