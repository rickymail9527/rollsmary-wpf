using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetMDAgentSearchRt : BaseListRt {

        [DataMember]
        public string pUsrID { get; set; }


        [DataMember]
        public XElement pSearchXML { get; set; }


    }
}