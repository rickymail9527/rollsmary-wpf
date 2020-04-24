using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Newtonsoft.Json;
using NLog;
using RollsMary.SignalR.Helper;

namespace RollsMary.SignalR.QueryNotification {
    public sealed class RabbitClient : IDisposable {
        private const string RABBITMQ_URL = "amqp://guest:guest@localhost:5672/";
        private const string RABBITMQ_EXCHANGE = "rollsmary_exchange";

        public sealed class QueryNotificationData : EventArgs {
            public readonly string QueryName;
            public readonly DataTable DataTable;

            public QueryNotificationData(string queryName, DataTable dataTable) {
                QueryName = queryName;
                DataTable = dataTable;
            }
        }

        public event EventHandler<QueryNotificationData> OnQueryNotificationDataReceived;
        
        private readonly object __mqLock = new object();
        private readonly EventWaitHandle __eventWaitHandle = new ManualResetEvent(false);
        private readonly CancellationTokenSource __cancellationTokenSource = new CancellationTokenSource();
        private Task __startServiceTask;
        private IConnection __mqConnection;
        private IModel __mqChannel;

        // ******************************************************************************** //

        public void Dispose() {
            try {
                Utils.LogInfo(LogManager.GetCurrentClassLogger(), "Dispose begin.").Log();

                // Cancel all tasks.
                __eventWaitHandle.Set();
                __cancellationTokenSource.Cancel();

                // Wait for all tasks to finish.
                __startServiceTask?.Wait();
                __startServiceTask = null;

                // Dispose objects.
                lock (__mqLock) {
                    __mqChannel?.Close();
                    __mqChannel?.Dispose();
                    __mqChannel = null;
                    __mqConnection?.Close();
                    __mqConnection?.Dispose();
                    __mqConnection = null;
                }
            }
            finally {
                Utils.LogInfo(LogManager.GetCurrentClassLogger(), "Dispose end.").Log();
            }
        }

        public void StartService(ICollection<string> queryNames) {
            // Do the rest in background.
            __startServiceTask = Task.Run(() => {
                try {
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    // Create connection.
                    CreateConnection();

                    // Skip if task already cancelled.
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    // Setup Rabbit MQ.
                    SetupRabbitMQ(queryNames);
                }
                catch (Exception _ex) {
                    Utils.LogError(LogManager.GetCurrentClassLogger(), $"StartService() failed, error: {_ex.Message}").Log();
                }
                finally {
                    Utils.LogInfo(LogManager.GetCurrentClassLogger(), "RabbitMQ setup done.").Log();
                }
            }, __cancellationTokenSource.Token);
        }

        private void CreateConnection() {
            Utils.LogInfo(LogManager.GetCurrentClassLogger(), $"RABBITMQ_URL: \"{RABBITMQ_URL}\"").Log();
            var _factory = new ConnectionFactory {HostName = "localhost"};
            _factory.Uri = new Uri(RABBITMQ_URL);

            _factory.RequestedHeartbeat = 30;
            _factory.AutomaticRecoveryEnabled = true;
            _factory.TopologyRecoveryEnabled = true;
            _factory.NetworkRecoveryInterval = TimeSpan.FromSeconds(10);

            {
                int _retryCount = 0;
                var _waitTimeOptions = new ExponentialBackoffWaitTime.WaitTimeOptions().WithExponentialTermMax(30 * 1000);
                ExponentialBackoffWaitTime _exponentialBackoffWaitTime = new ExponentialBackoffWaitTime(_waitTimeOptions);
                while (true) {
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    try {
                        Utils.LogInfo(LogManager.GetCurrentClassLogger(), $"Connecting to RabbitMQ at \"{RABBITMQ_URL}\"...").Log();
                        __mqConnection = _factory.CreateConnection();
                        __mqConnection.CallbackException += __mqConnection_CallbackException;
                        __mqConnection.ConnectionBlocked += __mqConnection_ConnectionBlocked;
                        __mqConnection.ConnectionRecoveryError += __mqConnection_ConnectionRecoveryError;
                        __mqConnection.ConnectionShutdown += __mqConnection_ConnectionShutdown;
                        __mqConnection.ConnectionUnblocked += __mqConnection_ConnectionUnblocked;
                        __mqConnection.RecoverySucceeded += __mqConnection_RecoverySucceeded;
                        break;
                    }
                    catch (RabbitMQ.Client.Exceptions.BrokerUnreachableException _ex) {
                        Utils.LogError(LogManager.GetCurrentClassLogger(), $"Connect to RabbitMQ failed: {_ex.Message}").Log();

                        _retryCount++;
                        int _waitTime = _exponentialBackoffWaitTime.GetWaitTime(_retryCount);
                        Utils.LogInfo(LogManager.GetCurrentClassLogger(), $"Will retry connect to RabbitMQ after {_waitTime} ms...").Log();
                        __eventWaitHandle.WaitOne(_waitTime);
                    }
                }
            }

            __mqChannel = __mqConnection.CreateModel();
        }

        private void SetupRabbitMQ(ICollection<string> queryNames) {
            try {
                var _consumer = new EventingBasicConsumer(__mqChannel);
                _consumer.Received += (model, ea) => OnReceived(ea);

                __mqChannel.ExchangeDeclare(exchange: RABBITMQ_EXCHANGE, type: "topic", durable: true);

                foreach (var _queryName in queryNames) {
                    SubscribeMQ(__mqChannel, _queryName, _consumer);

                    // //__mqChannel.ExchangeDeclare(exchange: eventBusConfig.Exchange, type: "topic", durable: true);

                    // var _queueName = __mqChannel.QueueDeclare(
                    //     queue: $"{_key}_queue",
                    //     durable: true,
                    //     exclusive: false,
                    //     autoDelete: false,
                    //     arguments: null).QueueName;

                    // var bindingKey = eventBusConfig.QueueBind;

                    // // __mqChannel.QueueBind(queue: _queueName,
                    // //                 exchange: eventBusConfig.Exchange,
                    // //                 routingKey: bindingKey);

                    // var _consumer = new EventingBasicConsumer(__mqChannel);
                    // _consumer.Received += (model, ea) => {
                    //     var body = ea.Body;
                    //     var message = Encoding.UTF8.GetString(body);
                    //     var routingKey = ea.RoutingKey;
                    //     Utils.LogInfo(LogManager.GetCurrentClassLogger(), " [x] Received '{0}':'{1}'",
                    //                     routingKey,
                    //                     message).Log();

                    //     __userHubContext.Clients.Group("suncrm-push").SendAsync("group-data", message);

                    //     __mqChannel.BasicAck(deliveryTag: ea.DeliveryTag, multiple: false);

                    //     // return negative ACK if necessary
                    //     //__mqChannel.BasicNack(deliveryTag: ea.DeliveryTag, multiple: false, requeue: _eventBusConfig.RequeueOnFailure);
                    // };

                    // Utils.LogInfo(LogManager.GetCurrentClassLogger(), "RabbitMQ queue binded: " + _queueName + " -- " + bindingKey).Log();

                    // // set prefetchCount to 1 if queue sequence is necessary
                    // //__mqChannel.BasicQos(prefetchSize: 0, prefetchCount: _eventBusConfig.PrefetchCount, global: false);

                    // __mqChannel.BasicConsume(queue: _queueName,
                    //                     autoAck: false,
                    //                     consumer: _consumer);
                }
            }
            catch (Exception _ex) {
                throw new Exception("RabbitMQ error", _ex);
            }
        }

        private void SubscribeMQ(IModel channel, string queryName, EventingBasicConsumer consumer) {
            var queueName = $"rollsmary_{queryName}_queue";
            channel.QueueDeclare(queue: queueName,
                                 durable: true,
                                 exclusive: false,
                                 autoDelete: false,
                                 arguments: null);

            var routingKey = queryName;    // Query name is used as routing key.
            channel.QueueBind(queue: queueName,
                              exchange: RABBITMQ_EXCHANGE,
                              routingKey: routingKey);

            Utils.LogInfo(LogManager.GetCurrentClassLogger(), "RabbitMQ queue binded: " + queueName + " -- " + routingKey).Log();

            //Channel.BasicQos(prefetchSize: 0, prefetchCount: EventConfig.PrefetchCount, global: false);
            channel.BasicConsume(queue: queueName,
                                 autoAck: false,
                                 consumer: consumer);
        }

        private void OnReceived(BasicDeliverEventArgs ea) {
            var _body = ea.Body;
            var _message = Encoding.UTF8.GetString(_body);
            var _routingKey = ea.RoutingKey;
            var _queryName = _routingKey;    // Query name is used as routing key.

            Utils.LogInfo(LogManager.GetCurrentClassLogger(), $" [x] Received '{_routingKey}':'{_message}'").Log();

            try {
                var _dataTable = JsonConvert.DeserializeObject<DataTable>(_message);
                OnQueryNotificationDataReceived?.Invoke(this, new QueryNotificationData(_queryName, _dataTable));
            }
            catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
                EventLog.WriteEntry("RollsMarySignalRService", "OnQueryNotificationDataReceived failed:" + _ex.Message, EventLogEntryType.Error);
                Utils.LogError(LogManager.GetCurrentClassLogger(), "OnQueryNotificationDataReceived failed: " + _ex.Message)
                     .LogField("query_name", _queryName)
                     .Log();
                return;
            }
            
            lock (__mqLock) {
                __mqChannel?.BasicAck(deliveryTag: ea.DeliveryTag, multiple: false);
            }

            // return negative ACK if necessary
            //__mqChannel.BasicNack(deliveryTag: ea.DeliveryTag, multiple: false, requeue: _eventBusConfig.RequeueOnFailure);
        }

        private void __mqConnection_CallbackException(object sender, CallbackExceptionEventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Callback Exception").Log();
        }

        private void __mqConnection_ConnectionBlocked(object sender, ConnectionBlockedEventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Connection Blocked").Log();
        }

        private void __mqConnection_ConnectionRecoveryError(object sender, ConnectionRecoveryErrorEventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Connection Recovery Error").Log();
        }

        private void __mqConnection_ConnectionShutdown(object sender, ShutdownEventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Connection Shutdown").Log();
        }

        private void __mqConnection_ConnectionUnblocked(object sender, EventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Connection Unblocked").Log();
        }

        private void __mqConnection_RecoverySucceeded(object sender, EventArgs e) {
            Utils.LogError(LogManager.GetCurrentClassLogger(), "RabbitMQ Recovery Succeeded").Log();
        }
    }
}
