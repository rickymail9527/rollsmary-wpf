using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCompanyRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pCName { get; set; }

        public int? pPageNum { get { return 1; } }
        public int? pPageSize { get { return 99999999; } }
    }
}