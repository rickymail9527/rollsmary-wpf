using System;

namespace RollsMary.Share.Models {

    public class SqlParamModel {
        public string pParamName { get; set; }

        public object pValue { get; set; }

        public System.Data.SqlDbType pSqlDbType { get; set; }

        public int pSize { get; set; }

    }
}