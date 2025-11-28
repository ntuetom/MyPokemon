# Unit Testing 建议

## 概述

本文档提供了为 MyPokemon 项目中的 ViewModel 编写单元测试的建议和最佳实践。

## 架构优势

当前项目架构非常适合单元测试：

✅ **依赖注入** - 所有依赖都通过 init 注入
✅ **Protocol 抽象** - 使用 Protocol 而非具体类型
✅ **Weak 引用** - Coordinator 使用 weak 避免循环引用
✅ **Actor 分离** - DataStore 分离了数据管理逻辑
✅ **Observable** - 使用 @Published 便于测试状态变化

## 测试策略

### 1. 创建 Mock 对象

已创建以下 Mock 类：

- **MockPokeAPIService** - 模拟 API 调用
- **MockFavoritesManager** - 模拟收藏管理
- **MockCoordinators** - 模拟导航协调器

### 2. 测试重点

#### PokemonHomeViewModel
- ✅ loadFeaturedPokemons() - 成功/失败场景
- ✅ loadTypes() - 成功/失败场景
- ✅ loadRegions() - 成功/失败场景
- ✅ toggleFavorite() - 添加/移除收藏
- ✅ didSelectPokemon() - 导航调用
- ✅ didTapFeaturedSeeMore() - 导航调用
- ✅ handleFavoritesDidChange() - 通知响应

#### PokeListViewModel
- ✅ loadPokemons() - 成功/失败场景
- ✅ loadMorePokemons() - 分页加载
- ✅ toggleFavorite() - 收藏状态
- ✅ didSelectPokemon() - 导航调用
- ✅ handleFavoritesDidChange() - 通知响应

#### PokeDetailViewModel
- ✅ loadPokemonDetail() - 成功/失败场景
- ✅ toggleFavorite() - 收藏状态
- ✅ handleFavoritesDidChange() - 通知响应

### 3. 测试异步代码

使用 Swift Concurrency 测试：

```swift
@MainActor
func testLoadPokemons_Success() async throws {
    // Given
    mockAPIService.mockPokemonList = mockResponse

    let expectation = XCTestExpectation(description: "Pokemons loaded")

    sut.$pokemons
        .dropFirst()
        .sink { pokemons in
            if !pokemons.isEmpty {
                expectation.fulfill()
            }
        }
        .store(in: &cancellables)

    // When
    sut.loadPokemons()

    // Then
    await fulfillment(of: [expectation], timeout: 2.0)
    XCTAssertEqual(sut.pokemons.count, 1)
}
```

### 4. 测试 Combine Publishers

使用 Combine 测试 @Published 属性变化：

```swift
var cancellables: Set<AnyCancellable>!

override func setUpWithError() throws {
    cancellables = []
}

func testPropertyChange() {
    let expectation = XCTestExpectation(description: "Property changed")

    sut.$isLoading
        .dropFirst() // 跳过初始值
        .sink { isLoading in
            if isLoading {
                expectation.fulfill()
            }
        }
        .store(in: &cancellables)

    // Trigger change...
}
```

### 5. 测试 NotificationCenter

测试跨 ViewModel 的通知：

```swift
func testHandleFavoritesDidChange() async throws {
    let expectation = XCTestExpectation(description: "Notification handled")

    sut.$pokemons
        .dropFirst()
        .sink { pokemons in
            if let first = pokemons.first, first.isFavorite {
                expectation.fulfill()
            }
        }
        .store(in: &cancellables)

    // Post notification
    let userInfo: [String: Any] = [
        FavoritesNotificationKey.pokemonId: 1,
        FavoritesNotificationKey.isFavorite: true
    ]
    NotificationCenter.default.post(
        name: .favoritesDidChange,
        object: nil,
        userInfo: userInfo
    )

    await fulfillment(of: [expectation], timeout: 2.0)
}
```

### 6. 测试导航

验证 Coordinator 方法调用：

```swift
func testDidSelectPokemon_CallsCoordinator() {
    // Given
    sut.pokemons = [mockPokemon]

    // When
    sut.didSelectPokemon(at: 0)

    // Then
    XCTAssertEqual(mockCoordinator.showPokemonDetailCallCount, 1)
    XCTAssertEqual(mockCoordinator.lastPokemonDetailId, 1)
}
```

## 最佳实践

### 1. 使用 @MainActor

SwiftUI ViewModel 测试需要在 MainActor 上运行：

```swift
@MainActor
final class PokeListViewModelTests: XCTestCase {
    // ...
}
```

### 2. Setup 和 Teardown

每个测试前后清理状态：

```swift
override func setUpWithError() throws {
    mockAPIService = MockPokeAPIService()
    mockFavoritesManager = MockFavoritesManager()
    cancellables = []

    sut = PokeListViewModel(
        apiService: mockAPIService,
        favoritesManager: mockFavoritesManager,
        coordinator: mockCoordinator
    )
}

override func tearDownWithError() throws {
    sut = nil
    mockAPIService = nil
    cancellables = nil
}
```

### 3. 命名规范

使用清晰的测试命名：

```
test[功能]_[场景]_[预期结果]
```

例如：
- `testLoadPokemons_Success_ReturnsPokemons`
- `testToggleFavorite_AddToFavorites_UpdatesState`
- `testLoadPokemons_NetworkError_SetsErrorMessage`

### 4. Given-When-Then 模式

```swift
func testExample() {
    // Given - 设置测试前提条件
    mockAPIService.mockPokemonList = mockResponse

    // When - 执行被测试的操作
    sut.loadPokemons()

    // Then - 验证结果
    XCTAssertEqual(sut.pokemons.count, 1)
}
```

### 5. 测试覆盖率目标

- ViewModel 逻辑：**80%+**
- 关键业务流程：**100%**
- UI 相关代码：可选

## 运行测试

### Xcode
```
Cmd + U - 运行所有测试
Cmd + Ctrl + Option + U - 重新运行上次测试
```

### 命令行
```bash
xcodebuild test -scheme MyPokemon -destination 'platform=iOS Simulator,name=iPhone 15'
```

## 持续集成

建议在 CI/CD 中：
1. 每次 Pull Request 运行测试
2. 监控测试覆盖率
3. 失败时阻止合并

## 测试文件概览

### ✅ 已完成的测试

#### 1. PokeListViewModelTests
- **testLoadPokemons_Success** - 成功加载 Pokemon 列表
- **testLoadPokemons_Failure** - 处理 API 错误
- **testLoadMorePokemons_Success** - 分页加载
- **testToggleFavorite_AddToFavorites** - 添加到收藏
- **testToggleFavorite_RemoveFromFavorites** - 从收藏移除
- **testDidSelectPokemon_CallsCoordinator** - 导航到详情页
- **testHandleFavoritesDidChange_UpdatesPokemon** - 响应收藏通知

#### 2. PokemonHomeViewModelTests
- **testLoadFeaturedPokemons_Success** - 成功加载 Featured Pokemon
- **testLoadFeaturedPokemons_Failure** - 处理加载错误
- **testLoadTypes_Success** - 成功加载类型列表
- **testLoadTypes_Failure** - 处理类型加载错误
- **testLoadRegions_Success** - 成功加载地区列表
- **testLoadRegions_Failure** - 处理地区加载错误
- **testToggleFavorite_AddToFavorites** - 添加到收藏
- **testToggleFavorite_RemoveFromFavorites** - 从收藏移除
- **testDidSelectPokemon_CallsCoordinator** - 导航到详情页
- **testDidTapFeaturedSeeMore_CallsCoordinator** - 导航到列表页
- **testHandleFavoritesDidChange_UpdatesPokemon** - 响应收藏通知
- **testHandleFavoritesDidChange_NonExistentPokemon_NoUpdate** - 忽略无关通知

#### 3. PokeDetailViewModelTests
- **testLoadPokemonDetail_Success** - 成功加载详情
- **testLoadPokemonDetail_Failure** - 处理加载错误
- **testLoadPokemonDetail_WithFavorite** - 加载已收藏的 Pokemon
- **testToggleFavorite_AddToFavorites** - 添加到收藏
- **testToggleFavorite_RemoveFromFavorites** - 从收藏移除
- **testToggleFavorite_WhenNoPokemonLoaded_DoesNothing** - 边界条件测试
- **testHandleFavoritesDidChange_UpdatesPokemon** - 响应收藏通知
- **testHandleFavoritesDidChange_DifferentPokemon_NoUpdate** - 忽略无关通知
- **testLoadPokemonDetail_WithStats_ParsesCorrectly** - Stats 数据解析

### 测试覆盖统计

| ViewModel | 测试数量 | 主要功能覆盖 |
|-----------|---------|------------|
| PokeListViewModel | 7 | ✅ 100% |
| PokemonHomeViewModel | 12 | ✅ 100% |
| PokeDetailViewModel | 9 | ✅ 100% |

### 特殊测试场景

#### 边界条件测试
- 空数据处理
- nil 值处理
- 越界访问保护
- 无关通知过滤

#### 异步测试
- API 调用测试
- Actor 并发测试
- Combine Publisher 测试

#### 通知测试
- NotificationCenter 跨组件通信
- 多次通知处理
- 通知过滤逻辑

## 下一步

1. ✅ 完成 PokeListViewModel 测试
2. ✅ 完成 PokemonHomeViewModel 测试
3. ✅ 完成 PokeDetailViewModel 测试
4. ⬜ 添加 DataStore 测试
5. ⬜ 添加 FavoritesManager 集成测试
6. ⬜ 添加 UI 测试（可选）

## 参考资源

- [XCTest Documentation](https://developer.apple.com/documentation/xctest)
- [Testing Swift Concurrency](https://developer.apple.com/wwdc21/10194)
- [Combine Testing](https://developer.apple.com/documentation/combine/testing)
