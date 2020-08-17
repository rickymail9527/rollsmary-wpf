using System;
using System.Diagnostics;
using System.Text;
using System.Threading;
using RabbitMQ.Client;
using RabbitMQ.Client.Events;

namespace RollsMary.SignalR_PitPad.QueryNotification {
    [DebuggerDisplay("{DebuggerDisplay,nq}")]
    public sealed class RabbitConsumer : IDisposable {
        public sealed class RabbitMessage : EventArgs {
            public readonly string RoutingKey;
            public readonly string Message;

            public RabbitMessage(string routingKey, string message) {
                RoutingKey = routingKey;
                Message = message;
            }
        }

        public event EventHandler<RabbitMessage> OnRabbitMessageReceived;
        private readonly ReaderWriterLockSlim __disposeLock = new ReaderWriterLockSlim();
        private bool __isDisposed;

        private readonly RabbitMQQueue __rabbitMQQueue;
        private readonly IModel __mqChannel;

        // ******************************************************************************** //

        public RabbitConsumer(IConnection mqConnection, RabbitMQQueue rabbitMQQueue) {
            if (mqConnection == null) throw new ArgumentNullException(nameof(mqConnection));

            __rabbitMQQueue = rabbitMQQueue ?? throw new ArgumentNullException(nameof(rabbitMQQueue));

            // Create channel.
            __mqChannel = mqConnection.CreateModel();

            // Declare exchange.
            __mqChannel.ExchangeDeclare(exchange: rabbitMQQueue.Exchange, type: "topic", durable: true);

            // Declare queue.
            __mqChannel.QueueDeclare(queue: rabbitMQQueue.QueueName, durable: rabbitMQQueue.Durable, exclusive: rabbitMQQueue.Exclusive, autoDelete: rabbitMQQueue.AutoDelete, arguments: null);

            // Bind queue to exchange.
            __mqChannel.QueueBind(queue: rabbitMQQueue.QueueName, exchange: rabbitMQQueue.Exchange, routingKey: rabbitMQQueue.BindingKey);

            // Setup channel prefetch count.
            __mqChannel.BasicQos(prefetchSize: 0, prefetchCount: (ushort) rabbitMQQueue.PrefetchCount, global: false);

            // Setup consumer.
            var _consumer = new EventingBasicConsumer(__mqChannel);
            _consumer.Received += (model, ea) => OnReceived(ea);
            __mqChannel.BasicConsume(queue: rabbitMQQueue.QueueName, autoAck: rabbitMQQueue.AutoAck, consumer: _consumer);
        }

        public void Dispose() {
            if (__isDisposed) {
                return;
            }

            OnRabbitMessageReceived = null;

            __disposeLock.EnterWriteLock();
            try {
                if (__isDisposed) {
                    return;
                }

                __isDisposed = true;

                try {
                    __mqChannel.Close();
                }
                catch {
                    // Failed, don't care.
                }

                __mqChannel.Dispose();
            }
            finally {
                __disposeLock.ExitWriteLock();
            }
        }

        private void OnReceived(BasicDeliverEventArgs ea) {
            var _body = ea.Body;
            var _message = Encoding.UTF8.GetString(_body);
            var _routingKey = ea.RoutingKey;

            DoInDisposeLock(() => {
                var _isSuccess = false;
                var _rabbitMessage = new RabbitMessage(_routingKey, _message);
                try {
                    OnRabbitMessageReceived?.Invoke(this, _rabbitMessage);
                    _isSuccess = true;
                }
                catch {
                    // ignored
                }

                // Manually ack the message.
                if (!__rabbitMQQueue.AutoAck) {
                    if (_isSuccess) {
                        __mqChannel.BasicAck(deliveryTag: ea.DeliveryTag, multiple: false);
                    }
                    else {
                        __mqChannel.BasicNack(deliveryTag: ea.DeliveryTag, multiple: false, requeue: __rabbitMQQueue.RequeueOnFailure);
                    }
                }
            });
        }

        private void DoInDisposeLock(Action action) {
            __disposeLock.EnterReadLock();
            try {
                if (__isDisposed) {
                    return;
                }

                action();
            }
            finally {
                __disposeLock.ExitReadLock();
            }
        }

        private string DebuggerDisplay => $"{__rabbitMQQueue.QueueName}: {__rabbitMQQueue.BindingKey}@{__rabbitMQQueue.Exchange}";
    }
}