using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetReturnMCommSetUsrRt : BaseListRt {
        [DataMember]
        public string pYearMth { get; set; }
    }
}
