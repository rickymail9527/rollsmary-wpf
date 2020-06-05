using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;
using System.ComponentModel;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    [Description("GetMDAgentSearch Request Model (模組)")]
    public class GetMDAgentSearchRt : BaseListRt {

        [DataMember]
        [Description("User Id (用戶編號)")]
        public string pUsrID { get; set; }


        [DataMember]
        [Description("AgentCode, Date, etc...")]
        public XElement pSearchXML { get; set; }


    }
}