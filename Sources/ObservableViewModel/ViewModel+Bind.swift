/// Binds sequence values to state fields on the main actor.
///
/// Each call waits for its sequence. Use a task group to bind multiple sequences concurrently:
///
/// ```swift
/// func observe() async {
///     let ticks = await ticker.ticks()
///     let times = await clock.times()
///     await withDiscardingTaskGroup { group in
///         group.addTask { await self.bind(ticks, to: \.count) }
///         group.addTask { await self.bind(times, to: \.time) }
///     }
/// }
/// ```
extension ViewModel {

    /// Writes each stream value to the state field until the stream finishes or the task is cancelled.
    public func bind<Value: Sendable>(
        _ stream: AsyncStream<Value>,
        to keyPath: WritableKeyPath<State, Value> & Sendable
    ) async {
        for await value in stream {
            await setState(keyPath, value)
        }
    }

    /// Writes each stream value to the state field until completion, cancellation, or failure.
    ///
    /// If the stream fails, throws its error and keeps the last state value.
    public func bind<Value: Sendable>(
        _ stream: AsyncThrowingStream<Value, any Error>,
        to keyPath: WritableKeyPath<State, Value> & Sendable
    ) async throws {
        for try await value in stream {
            await setState(keyPath, value)
        }
    }

    /// Writes each sequence value to the state field and propagates sequence errors.
    ///
    /// A sequence with failure type `Never` needs no `try`.
    /// The sequence must respond to cancellation for this call to stop when its task is cancelled.
    @available(iOS 18.0, macOS 15.0, *)
    public func bind<Sequence: AsyncSequence & Sendable>(
        _ sequence: Sequence,
        to keyPath: WritableKeyPath<State, Sequence.Element> & Sendable
    ) async throws(Sequence.Failure) where Sequence.Element: Sendable {
        for try await value in sequence {
            await setState(keyPath, value)
        }
    }
}
