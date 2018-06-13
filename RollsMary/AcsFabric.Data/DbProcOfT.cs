using Microsoft.SqlServer.Server;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace AcsFabric.Data {

    public class DbProcOf<T> where T : class, new() {
        private string __connectionString;
        private SqlCommand __command;
        private DataTable __dt;
        private SqlMetaData[] __SqlMetaData = new SqlMetaData[0];
        private int __RowCount = -1;

        public DbProcOf(string pProcedureName, string pConnectionString) {
            InitCommand(pProcedureName, pConnectionString, true, false);
        }

        public DbProcOf(string pProcedureName, string pConnectionString, int pPageNum, int pPageSize, string pSortOption = "") {
            InitCommand(pProcedureName, pConnectionString, true, true);
            __command.Parameters["@pPageNum"].Value = pPageNum;
            __command.Parameters["@pPageSize"].Value = pPageSize;
            __command.Parameters["@pSortOption"].Value = pSortOption;
        }

        public DbProcOf(SqlCommand pCmd, string pConnectionString) {
            __command = pCmd;
            __connectionString = pConnectionString;
        }

        public DbProcOf(string pProcedureName, string pConnectionString, bool pAddDefaultParam) {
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

        public SqlParameter getParameter(string pName) {
            return __command.Parameters[pName];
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

        public SqlParameter AddParameter(string pParameterName, List<T> values) {
            List<SqlDataRecord> sdr = Helper.Transform.ToSQLDataRecord<T>(values);
            SqlParameter p = new SqlParameter {
                ParameterName = "@" + pParameterName,
                SqlDbType = SqlDbType.Structured,
                Direction = ParameterDirection.Input,
                Value = sdr
            };
            __command.Parameters.Add(p);
            return p;
        }

        public int Execute() {
            SqlConnection cn = new SqlConnection(__connectionString);
            __command.Connection = cn;
            SqlDataAdapter da = new SqlDataAdapter(__command);
            DataSet ds = new DataSet("Result");
            try {
                cn.Open();
                da.Fill(ds);
                cn.Close();
                if (ds.Tables.Count > 0) {
                    __dt = ds.Tables[0];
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
                System.Diagnostics.Debug.WriteLine(ex.Message);
                throw ex;
            }
        }

        public int ExecuteNonQuery() {
            SqlConnection cn = new SqlConnection(__connectionString);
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

        public List<T> Resultset() {
            var _result = new List<T>();

            _result = Helper.Transform.ToList<T>(__dt);

            return _result;
        }
    }
}