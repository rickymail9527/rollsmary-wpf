using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTripDtlRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
