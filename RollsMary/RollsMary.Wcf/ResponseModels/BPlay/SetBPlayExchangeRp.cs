using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class SetBPlayExchangeRp : BaseListRp {

        [DataMember]
        public List<SetBPlayExchangeResult> wLst { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public char? pIsRtnTable { get; set; }

        [DataMember]
        public XElement pRtnTable { get; set; }
    }
}