using System.Data;
using System.Data.SqlClient;

namespace AcsFabric.Data {

    public class DbCmd {
        private System.Data.SqlClient.SqlCommand _cmd;
        private System.Data.SqlClient.SqlDataAdapter _da;
        private System.Data.SqlClient.SqlConnection _cn;

        public DbCmd(string pCmd, string pConnectionString) {
            _cn = new SqlConnection(pConnectionString);
            _cmd = new SqlCommand(pCmd, _cn);
            _da = new SqlDataAdapter(_cmd);
        }

        public DataTable ExecuteQuery() {
            DataTable dt = new DataTable();
            _da.Fill(dt);
            return dt;
        }
    }
}