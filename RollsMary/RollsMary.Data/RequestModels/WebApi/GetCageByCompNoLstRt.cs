using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCageByCompNoLstRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }
    }
}