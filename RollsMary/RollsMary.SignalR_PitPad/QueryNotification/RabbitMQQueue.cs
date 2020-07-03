using System.Collections.Generic;
using System.Diagnostics;

namespace RollsMary.SignalR_PitPad.QueryNotification {
    [DebuggerDisplay("{DebuggerDisplay,nq}")]
    public sealed class RabbitMQQueue {
        public string QueueName { get; private set; } = "";
        public bool Durable { get; private set; }
        public bool Exclusive { get; private set; }
        public bool AutoDelete { get; private set; }
        public string Exchange { get; private set; } = "";
        public string BindingKey { get; private set; } = "";
        public int PrefetchCount { get; private set; }
        public bool AutoAck { get; private set; }
        public bool RequeueOnFailure { get; private set; }

        // ******************************************************************************** //

        private string DebuggerDisplay {
            get {
                var _attributeList = new List<string>();
                if (Durable) _attributeList.Add(nameof(Durable));
                if (Exclusive) _attributeList.Add(nameof(Exclusive));
                if (AutoDelete) _attributeList.Add(nameof(AutoDelete));
                var _attributeString = _attributeList.Count > 0 ? $" ({string.Join(", ", _attributeList)})" : "";

                return $"{QueueName}{_attributeString}";
            }
        }
    }
}