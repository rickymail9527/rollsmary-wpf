using System;
using System.ComponentModel;

namespace CRM.Booking.Helper {
    public static class BgWorker {
        public static BackgroundWorker DoWork(Action work, Action callback, Action<Exception> exception = null) {
            Exception ex = null;

            var bgWorker = new BackgroundWorker();
            bgWorker.WorkerSupportsCancellation = true;
            bgWorker.WorkerReportsProgress = true;
            bgWorker.DoWork += (sender, e) => {
                try {
                    work?.Invoke();
                } catch (Exception exp) {
                    ex = exp;
                }
            };
            bgWorker.RunWorkerCompleted += (sender, e) => {
                if (!e.Cancelled) {
                    if (ex != null)
                        exception?.BeginInvoke(ex, null, null);
                    else
                        callback?.BeginInvoke(null, null);
                }
            };
            bgWorker.RunWorkerAsync();

            return bgWorker;
        }
    }
}
