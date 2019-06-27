using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetAgentCategoryLstRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

		[DataMember]
		public string pYearMth { get; set; }
	}
}