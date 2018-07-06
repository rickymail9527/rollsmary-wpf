using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentTypeRatioRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        //[DataMember]
        //public string pEndYear { get; set; }

        //[DataMember]
        //public string pEndMonth { get; set; }

        //[DataMember]
        //public int pNumOfMonth { get; set; }
    }
}