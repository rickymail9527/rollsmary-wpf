using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateCompNoRt : BaseRt {
        [DataMember]
        public System.Xml.Linq.XElement pXML { get; set; }
    }
}
