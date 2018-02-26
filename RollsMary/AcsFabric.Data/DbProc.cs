using AcsFabric.Data.Helper;
using Microsoft.SqlServer.Server;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Xml;

namespace AcsFabric.Data {

    public class DbProc {
        private string __SessionInfo;
        private string __connectionString;
        private SqlCommand __command;
        private DataTable __dt;
        private DataSet __ds;
        private SqlMetaData[] __SqlMetaData = new SqlMetaData[0];
        private int __RowCount = -1;

        public DbProc(string pProcedureName, string pConnectionString) {
            InitCommand(pProcedureName, pConnectionString, true, false);
        }

        public DbProc(string pProcedureName, string pConnectionString, int pPageNum, int pPageSize, string pSortOption = "") {
            InitCommand(pProcedureName, pConnectionString, true, true);
            __command.Parameters["@pPageNum"].Value = pPageNum;
            __command.Parameters["@pPageSize"].Value = pPageSize;
            __command.Parameters["@pSortOption"].Value = pSortOption;
        }

        public DbProc(SqlCommand pCmd, string pConnectionString) {
            __command = pCmd;
            __connectionString = pConnectionString;
        }

        public DbProc(string pProcedureName, string pConnectionString, bool pAddDefaultParam) {
            InitCommand(pProcedureName, pConnectionString, pAddDefaultParam, false);
        }

        private void InitCommand(string pProcedureName, string pConnectionString, bool pAddDefaultParam, bool pAddReportParam) {
            __connectionString = pConnectionString;
            __command = new SqlCommand() {
                CommandType = System.Data.CommandType.StoredProcedure,
                CommandText = pProcedureName
            };

            if (pAddDefaultParam) {
                AddDefaultParameters();
            }
            if (pAddReportParam) {
                AddReportParameters();
            }
        }

        private void AddReportParameters() {
            SqlParameter p;
            p = new SqlParameter() {
                ParameterName = "@pPageNum",
                SqlDbType = System.Data.SqlDbType.Int,
                Direction = ParameterDirection.Input
            };
            __command.Parameters.Add(p);

            p = new SqlParameter() {
                ParameterName = "@pPageSize",
                SqlDbType = System.Data.SqlDbType.Int,
                Direction = ParameterDirection.Input
            };
            __command.Parameters.Add(p);
            p = new SqlParameter() {
                ParameterName = "@pSortOption",
                SqlDbType = System.Data.SqlDbType.VarChar,
                Size = 50,
                Direction = ParameterDirection.Input
            };
            __command.Parameters.Add(p);
            p = new SqlParameter() {
                ParameterName = "@pRecCount",
                SqlDbType = System.Data.SqlDbType.Int,
                Direction = ParameterDirection.Output
            };
            __command.Parameters.Add(p);
        }

        public string SessionInfo {
            get { return __command.Parameters["@pSessionInfo"].Value.ToString(); }
            set { __command.Parameters["@pSessionInfo"].Value = value; }
        }

        public string SortOption {
            get { return __command.Parameters["@pSortOption"].Value.ToString(); }
            set { __command.Parameters["@pSortOption"].Value = value; }
        }

        public int RtnCode {
            get {
                if (__command.Parameters.Contains("@pRtnCode")) {
                    return System.Convert.ToInt16(__command.Parameters["@pRtnCode"].Value);
                }
                else {
                    return 0;
                }
            }
        }

        public int RowCount {
            get { return __RowCount; }
        }

        public string ErrMessage {
            get {
                if (__command.Parameters.Contains("@pErrMessage")) {
                    return __command.Parameters["@pErrMessage"].Value.ToString();
                }
                else {
                    return "";
                }
            }
        }

        public Int64 RtnRecRID {
            get {
                if (__command.Parameters.Contains("@pRtnRecRID")) {
                    return Convert.ToInt64(__command.Parameters["@pRtnRecRID"].Value);
                }
                else {
                    return 0;
                }
            }
        }

        public SqlParameter getParameter(string pName) {
            return __command.Parameters[pName];
        }

        public SqlParameter getParameter(int pIndex) {
            return __command.Parameters[pIndex];
        }

        private void AddDefaultParameters() {
            SqlParameter p;
            p = new SqlParameter() {
                ParameterName = "@pSessionInfo",
                SqlDbType = System.Data.SqlDbType.VarChar,
                Size = 255,
                Direction = ParameterDirection.Input
            };
            __command.Parameters.Add(p);

            p = new SqlParameter() {
                ParameterName = "@pRtnCode",
                SqlDbType = System.Data.SqlDbType.VarChar,
                Size = 200,
                Direction = ParameterDirection.Output
            };
            __command.Parameters.Add(p);
            p = new SqlParameter() {
                ParameterName = "@pErrMessage",
                SqlDbType = System.Data.SqlDbType.VarChar,
                Size = 2000,
                Direction = ParameterDirection.Output
            };
            __command.Parameters.Add(p);
        }

        public SqlParameter AddParameter(string pParameterName, SqlDbType pType, ParameterDirection pDirection) {
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = pType,
                Direction = pDirection
            };
            __command.Parameters.Add(p);
            return p;
        }

        public SqlParameter AddParameter(string pParameterName, SqlDbType pType, int pSize, ParameterDirection pDirection) {
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = pType,
                Size = pSize,
                Direction = pDirection
            };
            __command.Parameters.Add(p);
            return p;
        }

        public SqlParameter AddParameter(string pParameterName, int pPrecision, int pScale, ParameterDirection pDirection) {
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = SqlDbType.Decimal,
                Scale = (byte)pScale,
                Precision = (byte)pPrecision,
                Direction = pDirection
            };
            __command.Parameters.Add(p);
            return p;
        }

        public SqlParameter AddParameter<T>(string pParameterName, List<T> values) where T : class {
            List<SqlDataRecord> sdr = AcsFabric.Data.Helper.Transform.ToSQLDataRecord<T>(values);
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = SqlDbType.Structured,
                Direction = ParameterDirection.Input,
                Value = sdr
            };
            __command.Parameters.Add(p);
            return p;
        }

        public SqlParameter AddParameter(string pParameterName, List<SqlDataRecord> pSqlDataRecords) {
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = SqlDbType.Structured,
                Direction = ParameterDirection.Input,
                Value = pSqlDataRecords
            };
            __command.Parameters.Add(p);
            return p;
        }

        public SqlParameter AddParameterXML<T>(string pParameterName, T pValue) where T : class {
            List<T> _list = new List<T>();
            _list.Add(pValue);
            return AddParameterXML<T>(pParameterName, _list);
        }

        public SqlParameter AddParameterXML<T>(string pParameterName, List<T> values) where T : class {
            XmlDocument _xdoc = Transform.ToXML<T>(values);
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = SqlDbType.Xml,
                Direction = ParameterDirection.Input,
                Value = _xdoc.InnerXml
            };
            __command.Parameters.Add(p);
            return p;
        }

        // SP return -1 if failed
        public int Execute() {
            using (SqlConnection cn = new SqlConnection(__connectionString)) {
                __command.Connection = cn;
                SqlDataAdapter da = new SqlDataAdapter(__command);
                DataSet ds = new DataSet("Result");
                try {
                    cn.Open();
                    da.Fill(ds);
                    cn.Close();
                    if (ds.Tables.Count > 0) {
                        __ds = ds;
                        __dt = ds.Tables[ds.Tables.Count - 1];
                        if (__command.Parameters.Contains("@pRecCount")) {
                            __RowCount = System.Convert.ToInt32(__command.Parameters["@pRecCount"].Value);
                        }
                        else {
                            __RowCount = __dt.Rows.Count;
                        }
                    }
                    return this.RtnCode;
                }
                catch (Exception ex) {
                    throw (ex);
                }
            }
        }

        public int ExecuteNonQuery() {
            using (SqlConnection cn = new SqlConnection(__connectionString)) {
                __command.Connection = cn;
                // SqlDataAdapter da = new SqlDataAdapter(__command);
                // DataSet ds = new DataSet("Result");
                try {
                    cn.Open();
                    __command.ExecuteNonQuery();
                    cn.Close();
                    return this.RtnCode;
                }
                catch (Exception ex) {
                    System.Diagnostics.Debug.WriteLine(ex.Message);
                    throw ex;
                }
            }
        }

        public List<T> Resultset<T>() where T : new() {
            var _result = new List<T>();
            _result = Helper.Transform.ToList<T>(__dt);
            return _result;
        }

        public List<T> Resultset<T>(int pIndex) where T : new() {
            var _result = new List<T>();
            _result = Helper.Transform.ToList<T>(__ds.Tables[pIndex]);
            return _result;
        }

        public DataTable DataTable {
            get { return __dt; }
        }
    }
}