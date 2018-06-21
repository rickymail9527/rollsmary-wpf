using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_SetOperateTableHisRt : BaseRt {

        [DataMember]
        public string pXMLStr { get; set; }

        [DataMember]
        public int? pTestMode { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
