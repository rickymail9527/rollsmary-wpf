using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetSpecifyDinnerRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public int pPageNum { get; set; }
        [DataMember]
        public int pPageSize { get; set; }
    }
}
