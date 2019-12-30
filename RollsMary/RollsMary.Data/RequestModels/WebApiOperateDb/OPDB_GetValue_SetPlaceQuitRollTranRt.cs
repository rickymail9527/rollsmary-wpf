using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_SetPlaceQuitRollTranRt : BaseRt {
        [DataMember]
        public XElement pXML { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public decimal? pCustWinLoss { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }
}
