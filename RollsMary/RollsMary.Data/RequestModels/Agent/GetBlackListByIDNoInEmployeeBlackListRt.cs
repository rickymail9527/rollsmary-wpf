using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetBlackListByIDNoInEmployeeBlackListRt : BaseListRt {

        [DataMember]
        public string pIDNo { get; set; }

    }
}
