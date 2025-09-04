import SwiftUI
import MapKit

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var tappedCoordinate: CLLocationCoordinate2D?
    @State private var res = [eonet]()
    @State private var showingSavedEvents = false
    var body: some View {
        VStack {
            MapView(tappedCoordinate: $tappedCoordinate)
                .edgesIgnoringSafeArea(.top)
                .frame(height: 300)
            
            if let coordinate = tappedCoordinate {
                Text("Latitude: \(coordinate.latitude), Longitude: \(coordinate.longitude)")
                    .padding()
            } else {
                Text("Tap on the map to see coordinates")
                    .padding()
            }
            
            Button("Get Geological Event Info"){
                Task{
                    await fetchData()
                }
            }
            
            List(res, id: \.id) { event in
                VStack(alignment: .leading){
                    Text("Event ID: \(event.id ?? "")")
                    Text("Event Title: \(event.title)")
                    if event.closed != nil{
                        Text("Event Completed")
                    }
                    else{
                        Text("Ongoing")
                    }
                    if let categories = event.categories {
                        ForEach(categories, id: \.id) { category in
                            Text("Category: \(category.title ?? "")")
                        }
                    }
                    
                    Button("Save this Event"){
                        print("hello")
                        let newEvent = Entity(context: viewContext)
                        newEvent.title = event.title
                        newEvent.id = event.id
                        if event.closed != nil{
                            newEvent.closed = "Event Completed"
                        }
                        else{
                            newEvent.closed = "Ongoing"
                        }
                        newEvent.category = event.title
                        
                        saveEvent(event: newEvent)
                    }
                }
            }
            
            Spacer()
            
            Button("View Saved Geological Events"){
                showingSavedEvents = true
            }
            .sheet(isPresented: $showingSavedEvents) {
                            SavedEventsView()
                                .environment(\.managedObjectContext, viewContext)
                        }
            
            Spacer()
        }
    }
    
    func saveEvent(event: Entity) {
        print("Event to be saved:")
            print("Title: \(event.title ?? "N/A")")
            print("ID: \(event.id ?? "N/A")")
            print("Category: \(event.category ?? "N/A")")
            print("Closed: \(event.closed ?? "N/A")")
            do {
               
                viewContext.insert(event)
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Error saving event: \(error.localizedDescription)")            }
        }
    
    func fetchData() async {
        guard let coordinates = tappedCoordinate else {
            print("Error: No coordinates available")
            return
        }
        
        let bbox = "\(coordinates.longitude - 5),\(coordinates.latitude - 5),\(coordinates.longitude + 5),\(coordinates.latitude + 5)"
        
        guard let url = URL(string:"https://eonet.gsfc.nasa.gov/api/v3/events?bbox=\(bbox)&limit=10&status=all") else {
            print("Error: Invalid URL")
            return
        }
        
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            if let jsonString = String(data: data, encoding: .utf8) {
            } else {
                print("Error: Unable to convert data to string")
                return
            }
            
            let decodedResponse = try JSONDecoder().decode(EventList.self, from: data)
            res = decodedResponse.events
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }

}



struct SavedEventsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [],
        animation: .default)
    private var events: FetchedResults<Entity>

    var body: some View {
        NavigationView {
            List {
                ForEach(events) { event in
                    VStack(alignment: .leading) {
                        Text("Event ID: \(event.id ?? "")")
                        Text("Event Title: \(event.title ?? "")")
                        Text("Event Status: \(event.closed ?? "")") 
                    }
                    Button(action: {
                        deleteEvent(event)
                    }) {
                        Image(systemName: "trash")
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Saved Events")
        }
    }
    
    private func deleteEvent(_ event: Entity) {
        withAnimation {
            viewContext.delete(event)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting event: \(error.localizedDescription)")
            }
        }
    }
}


struct MapView: UIViewRepresentable {
    @Binding var tappedCoordinate: CLLocationCoordinate2D?
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        
        
        
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.mapTapped(sender:)))
        mapView.addGestureRecognizer(tapGesture)
        
        return mapView
    }
    
    func updateUIView(_ uiView: MKMapView, context: Context) {
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapView
        
        init(parent: MapView) {
            self.parent = parent
        }
        
        @objc func mapTapped(sender: UITapGestureRecognizer) {
            let mapView = sender.view as! MKMapView
            let touchPoint = sender.location(in: mapView)
            let coordinate = mapView.convert(touchPoint, toCoordinateFrom: mapView)
            parent.tappedCoordinate = coordinate
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
    }
}
