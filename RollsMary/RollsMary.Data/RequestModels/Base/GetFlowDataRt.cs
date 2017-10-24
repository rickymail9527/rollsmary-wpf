using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetFlowDataRt : BaseListRt {

        [DataMember]
        public string pSqlCmd { get; set; }

        [DataMember]
        public List<SqlParamModel> pSqlParam { get; set; }
    }
}