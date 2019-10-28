namespace RollsMary.Models.Helper {

    /// <summary>
    /// viewModel向windows发送一个需要“确定、取消”的消息
    /// “确定”后通过Callback回调ViewModel的Fn
    /// </summary>
    /// <typeparam name="T">T maybe Action,Action'T'……</typeparam>
    public class MsgBoxActionMessage<T> {

        public string Header { get; set; }

        public string Content { get; set; }

        public object Buttons { get; set; }

        public T Callback { get; set; }
    }
}