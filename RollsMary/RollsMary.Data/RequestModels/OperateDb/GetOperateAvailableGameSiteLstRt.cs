using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateAvailableGameSiteLstRt : BaseListRt {

        [DataMember]
        public string pCurrentPlaceCode { get; set; }

    }
}
