using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_GetRollingLatest3MonthsRt : BaseRt {
        [DataMember]
        public XElement pXML { get; set; }
    }
}
