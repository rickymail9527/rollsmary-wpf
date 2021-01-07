using System;
using System.ComponentModel;

namespace RollsMary.Share.Helper {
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
                        exception?.Invoke(ex);
                    else
                        callback?.Invoke();
                }

                bgWorker.Dispose();
            };
            bgWorker.RunWorkerAsync();

            return bgWorker;
        }
    }
}
