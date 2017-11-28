using System;
using System.Collections.Generic;
using System.Text;

namespace ApplicationInstance.Messaging
{
    /// <summary>
    /// This defines the tranport modes that can be used for interprocess communication.
    /// </summary>
    public enum XDTransportMode
    {
        /// <summary>
        /// Uses Windows Messaging to pass data beteen processes using WM_COPYDATA. This mode
        /// is ideal for performant communication between windows form based applications.
        /// </summary>
        WindowsMessaging,
        /// <summary>
        /// Uses file watchers to trigger events and pass data between processes. This mode can 
        /// be used within non-form based applications such as Windows Services.
        /// </summary>
        IOStream,
        MailSlot
    }
}
