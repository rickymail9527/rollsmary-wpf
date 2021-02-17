using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineCageRollingDtlRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pYearMonth { get; set; }
    }
}