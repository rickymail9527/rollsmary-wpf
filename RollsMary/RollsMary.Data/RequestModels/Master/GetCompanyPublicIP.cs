using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCompanyPublicIPRt : BaseListRt {

        [DataMember]
        public int? wRowID { get; set; }

        [DataMember]
        public int? wCompNo { get; set; }

        [DataMember]
        public string wSitePublicIP { get; set; }

        [DataMember]
        public char? wStatus { get; set; }

     

    }
}