using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateCompByFiltersRt : BaseListRt {

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIsSystem { get; set; }
    }
}