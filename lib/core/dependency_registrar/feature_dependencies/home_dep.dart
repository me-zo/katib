import 'package:get_it/get_it.dart';
import 'package:katib/features/home/presentation/home_provider.dart';

void homeDependencies(GetIt sl) {
  sl.registerFactory<HomeProvider>(() => HomeProvider());
}
