using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using RollsMary.SignalR_PitPad.Helper;

namespace RollsMary.SignalR_PitPad.QueryNotification {
    public sealed class RabbitMQQueueConfig {
        private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";
        private readonly List<RabbitMQQueue> __rabbitMQQueues;

        // ******************************************************************************** //

        public RabbitMQQueueConfig() {
            var _dbConnectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;
            __rabbitMQQueues = LoadRabbitMQQueues(_dbConnectionStr);
        }

        public List<RabbitMQQueue> GetRabbitMQQueues() {
            return __rabbitMQQueues;
        }

        private static List<RabbitMQQueue> LoadRabbitMQQueues(string dbConnectionStr) {
            // Load RabbitMQ queues from DB.
            const string sql = @"SELECT [QueueName], [Durable], [Exclusive], [AutoDelete], [Exchange], [BindingKey], [PrefetchCount], [AutoAck], [RequeueOnFailure]
                                   FROM [MQQueueV3]
                                  WHERE [ServiceType] = 'rollsmary-signalr-pitpad'";

            using (SqlConnection _sqlConn = new SqlConnection(dbConnectionStr)) {
                using (SqlCommand _sqlObserveCmd = new SqlCommand()) {
                    _sqlObserveCmd.Connection = _sqlConn;
                    _sqlObserveCmd.Connection.Open();

                    _sqlObserveCmd.CommandType = CommandType.Text;
                    _sqlObserveCmd.CommandText = sql;

                    _sqlObserveCmd.Notification = null;

                    DataTable _tbl = new DataTable();
                    using (SqlDataReader _reader = _sqlObserveCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                    }

                    var _rabbitMQQueues = _tbl.DataTableToList<RabbitMQQueue>();
                    return _rabbitMQQueues;
                }
            }
        }
    }
}