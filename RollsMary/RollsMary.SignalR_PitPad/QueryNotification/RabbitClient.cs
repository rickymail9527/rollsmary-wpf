using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;
using Newtonsoft.Json;
using RollsMary.SignalR_PitPad.Helper;

namespace RollsMary.SignalR_PitPad.QueryNotification {
    public sealed class RabbitClient : IDisposable {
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
        private readonly List<RabbitConsumer> __rabbitConsumers = new List<RabbitConsumer>();

        // ******************************************************************************** //

        public void Dispose() {
            try {
                Console.WriteLine("Dispose begin.");

                // Cancel all tasks.
                __eventWaitHandle.Set();
                __cancellationTokenSource.Cancel();

                // Wait for all tasks to finish.
                __startServiceTask?.Wait();
                __startServiceTask = null;

                // Dispose objects.
                lock (__mqLock) {
                    foreach (var _rabbitConsumer in __rabbitConsumers) {
                        _rabbitConsumer.Dispose();
                    }

                    __rabbitConsumers.Clear();

                    __mqConnection?.Close();
                    __mqConnection?.Dispose();
                    __mqConnection = null;
                }
            }
            finally {
                Console.WriteLine("Dispose end.");
            }
        }

        public void StartService() {
            // Do the rest in background.
            __startServiceTask = Task.Run(() => {
                try {
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    // Load RabbitMQ queues.
                    var _rabbitMQQueues = new RabbitMQQueueConfig().GetRabbitMQQueues();

                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }
                    
                    // Create connection.
                    CreateConnection();

                    // Skip if task already cancelled.
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    // Setup RabbitMQ.
                    SetupRabbitMQ(_rabbitMQQueues);
                }
                catch (Exception _ex) {
                    Console.WriteLine($"StartService() failed, error: {_ex.Message}");
                    EventLog.WriteEntry("RollsMarySignalR_PitPadService", $"StartService() failed, error: {_ex.Message}", EventLogEntryType.Error);
                }
                finally {
                    Console.WriteLine("RabbitMQ setup done.");
                }
            }, __cancellationTokenSource.Token);
        }

        private void CreateConnection() {
            var _rabbitMQUrl = ConfigurationManager.AppSettings["RABBITMQ_URL"];
            Console.WriteLine($"RABBITMQ_URL: \"{_rabbitMQUrl}\"");
            var _factory = new ConnectionFactory {HostName = "localhost"};
            _factory.Uri = new Uri(_rabbitMQUrl);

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
                        Console.WriteLine($"Connecting to RabbitMQ at \"{_rabbitMQUrl}\"...");
                        __mqConnection = _factory.CreateConnection($"{nameof(RollsMary)}.{nameof(RollsMary.SignalR_PitPad)}");
                        __mqConnection.CallbackException += __mqConnection_CallbackException;
                        __mqConnection.ConnectionBlocked += __mqConnection_ConnectionBlocked;
                        __mqConnection.ConnectionRecoveryError += __mqConnection_ConnectionRecoveryError;
                        __mqConnection.ConnectionShutdown += __mqConnection_ConnectionShutdown;
                        __mqConnection.ConnectionUnblocked += __mqConnection_ConnectionUnblocked;
                        __mqConnection.RecoverySucceeded += __mqConnection_RecoverySucceeded;
                        break;
                    }
                    catch (RabbitMQ.Client.Exceptions.BrokerUnreachableException _ex) {
                        Console.WriteLine($"Connect to RabbitMQ failed: {_ex.Message}");
                        EventLog.WriteEntry("RollsMarySignalR_PitPadService", $"Connect to RabbitMQ failed: {_ex.Message}", EventLogEntryType.Error);

                        _retryCount++;
                        int _waitTime = _exponentialBackoffWaitTime.GetWaitTime(_retryCount);
                        Console.WriteLine($"Will retry connect to RabbitMQ after {_waitTime} ms...");
                        __eventWaitHandle.WaitOne(_waitTime);
                    }
                }
            }
        }

        private void SetupRabbitMQ(List<RabbitMQQueue> rabbitMQQueues) {
            try {
                // Setup consumers.
                foreach (var _rabbitMQQueue in rabbitMQQueues) {
                    if (__cancellationTokenSource.Token.IsCancellationRequested) {
                        return;
                    }

                    // Setup consumer.
                    var _rabbitConsumer = new RabbitConsumer(__mqConnection, _rabbitMQQueue);
                    _rabbitConsumer.OnRabbitMessageReceived += (sender, rabbitMessage) => OnRabbitMessageReceived(rabbitMessage);
                    __rabbitConsumers.Add(_rabbitConsumer);

                    // Write log.
                    var _logProperties = new[] {
                        $"{nameof(_rabbitMQQueue.QueueName)}={_rabbitMQQueue.QueueName}",
                        $"{nameof(_rabbitMQQueue.Exchange)}={_rabbitMQQueue.Exchange}",
                        $"{nameof(_rabbitMQQueue.BindingKey)}={_rabbitMQQueue.BindingKey}",
                    };
                    Console.WriteLine($"RabbitMQ consumer created. {string.Join(", ", _logProperties)}");
                }
            }
            catch (Exception _ex) {
                throw new Exception($"{nameof(RabbitClient)}.{nameof(SetupRabbitMQ)} error: {_ex.Message}", _ex);
            }
        }

        private void OnRabbitMessageReceived(RabbitConsumer.RabbitMessage rabbitMessage) {
            var _queryName = rabbitMessage.RoutingKey;    // Query name is used as routing key.

            Console.WriteLine($" [x] Received '{_queryName}':'{rabbitMessage.Message}'");

            try {
                var _dataTable = JsonConvert.DeserializeObject<DataTable>(rabbitMessage.Message);
                OnQueryNotificationDataReceived?.Invoke(this, new QueryNotificationData(_queryName, _dataTable));
            }
            catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
                EventLog.WriteEntry("RollsMarySignalR_PitPadService", $"OnQueryNotificationDataReceived failed (queryName={_queryName}): {_ex.Message}", EventLogEntryType.Error);
                throw;
            }
        }

        private void __mqConnection_CallbackException(object sender, CallbackExceptionEventArgs e) {
            Console.WriteLine("RabbitMQ Callback Exception");
            EventLog.WriteEntry("RollsMarySignalR_PitPadService", "RabbitMQ Callback Exception", EventLogEntryType.Error);
        }

        private void __mqConnection_ConnectionBlocked(object sender, ConnectionBlockedEventArgs e) {
            Console.WriteLine("RabbitMQ Connection Blocked");
            EventLog.WriteEntry("RollsMarySignalR_PitPadService", "RabbitMQ Connection Blocked", EventLogEntryType.Error);
        }

        private void __mqConnection_ConnectionRecoveryError(object sender, ConnectionRecoveryErrorEventArgs e) {
            Console.WriteLine("RabbitMQ Connection Recovery Error");
            EventLog.WriteEntry("RollsMarySignalR_PitPadService", "RabbitMQ Connection Recovery Error", EventLogEntryType.Error);
        }

        private void __mqConnection_ConnectionShutdown(object sender, ShutdownEventArgs e) {
            if (e.Initiator != ShutdownInitiator.Application) {
                Console.WriteLine("RabbitMQ Connection Shutdown");
                EventLog.WriteEntry("RollsMarySignalR_PitPadService", "RabbitMQ Connection Shutdown", EventLogEntryType.Error);
            }
        }

        private void __mqConnection_ConnectionUnblocked(object sender, EventArgs e) {
            Console.WriteLine("RabbitMQ Connection Unblocked");
            EventLog.WriteEntry("RollsMarySignalR_PitPadService", "RabbitMQ Connection Unblocked", EventLogEntryType.Error);
        }

        private void __mqConnection_RecoverySucceeded(object sender, EventArgs e) {
            Console.WriteLine("RabbitMQ Recovery Succeeded");
        }
    }
}
