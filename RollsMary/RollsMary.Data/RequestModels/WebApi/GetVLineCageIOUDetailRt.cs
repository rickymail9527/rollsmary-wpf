using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineCageIOUDetailRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public int pPageSize { get; set; }

        [DataMember]
        public int pPageNum { get; set; }
    }
}