using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCompany_ByCompNoRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }
    }
}