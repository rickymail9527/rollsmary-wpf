using System;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetOperateRollingForCounterRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public XElement pXML { get; set; }
    }
}
