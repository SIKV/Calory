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
        router.push(.settings)
        router.push(.settings)
        
        #expect(router.path == [.settings, .settings])
    }
    

    @Test func popRemovesOnlyTheLastRoute() {
        router.push(.settings)
        router.push(.settings)
        
        router.pop()
        
        #expect(router.path == [.settings])
    }

    @Test func popOnEmptyPathDoesNothing() {
        router.pop()
        #expect(router.path.isEmpty)
    }

    @Test func popToRootClearsEverything() {
        router.push(.settings)
        router.push(.settings)
        
        router.popToRoot()
        
        #expect(router.path.isEmpty)
    }

    @Test func navigationDoesNotTouchSheet() {
        router.present(.addFood)
        router.push(.settings)
        
        router.popToRoot()
        
        #expect(router.sheet == .addFood)
    }

      
    @Test func presentSetsSheet() {
        router.present(.addFood)
        
        #expect(router.sheet == .addFood)
    }

    @Test func dismissClearsSheet() {
        router.present(.addFood)
        
        router.dismissSheet()
        
        #expect(router.sheet == nil)
    }
}
