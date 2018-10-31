using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_PointSetMstDtlListRt : BaseListRt {
        [DataMember]
        public string pLocGrp { get; set; }
    }
}
