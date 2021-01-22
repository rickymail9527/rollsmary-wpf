using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUoIOURecordHisRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}