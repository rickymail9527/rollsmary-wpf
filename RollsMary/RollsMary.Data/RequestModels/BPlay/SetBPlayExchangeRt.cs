using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class SetBPlayExchangeRt : BaseRt {

        [DataMember]
        public long pBPlayTranRID;

        [DataMember]
        public char pRunInsert;

        [DataMember]
        public long pUpdBy;

        [DataMember]

        public long pAuthBy;

        [DataMember]
        public int pCompNo;

        [DataMember]
        public string pGuid;

        [DataMember]
        public char? pIsRtnTable;

        [DataMember]
        public XElement pRtnTable;

    }
}