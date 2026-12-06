import Observation
import Testing
@testable import Calory

struct RouterTests {
    let router = Router()
    
    @Test func startsEmpty() {
        #expect(router.path.isEmpty)
        #expect(router.sheet == nil)
    }
    
    @Test func pushAppendsRoutesInOrder() {
        router.push(.addFood)
        router.push(.sendFeedback)
        
        #expect(router.path == [.addFood, .sendFeedback])
    }
    

    @Test func popRemovesOnlyTheLastRoute() {
        router.push(.addFood)
        router.push(.sendFeedback)
        
        router.pop()
        
        #expect(router.path == [.addFood])
    }

    @Test func popOnEmptyPathDoesNothing() {
        router.pop()
        #expect(router.path.isEmpty)
    }

    @Test func popToRootClearsEverything() {
        router.push(.addFood)
        router.push(.sendFeedback)
        
        router.popToRoot()
        
        #expect(router.path.isEmpty)
    }

    @Test func navigationDoesNotTouchSheet() {
        router.present(.addFood)
        router.push(.sendFeedback)
        
        router.popToRoot()
        
        #expect(router.sheet == .addFood)
    }

      
    @Test func presentSetsSheet() {
        router.present(.addFood)
        
        #expect(router.sheet == .addFood)
    }

    @Test func presentReplacesCurrentSheet() {
        router.present(.addFood)
        router.present(.sendFeedback)
        
        #expect(router.sheet == .sendFeedback)
    }

    @Test func dismissClearsSheet() {
        router.present(.addFood)
        
        router.dismissSheet()
        
        #expect(router.sheet == nil)
    }
}
