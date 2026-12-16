package Box2D.Dynamics.Contacts
{
   import Box2D.Collision.Shapes.b2CircleShape;
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Collision.b2Collision;
   import Box2D.Collision.b2ContactPoint;
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2ContactListener;
   
   public class b2CircleContact extends b2Contact
   {
      
      private static const s_evalCP:b2ContactPoint = new b2ContactPoint();
      
      private var m_manifolds:Array = [new b2Manifold()];
      
      public var m_manifold:b2Manifold;
      
      private var m0:b2Manifold = new b2Manifold();
      
      public function b2CircleContact(param1:b2Shape, param2:b2Shape)
      {
         super(param1,param2);
         this.m_manifold = this.m_manifolds[0];
         this.m_manifold.pointCount = 0;
         var _loc3_:b2ManifoldPoint = this.m_manifold.points[0];
         _loc3_.normalImpulse = 0;
         _loc3_.tangentImpulse = 0;
      }
      
      public static function Create(param1:b2Shape, param2:b2Shape, param3:*) : b2Contact
      {
         return new b2CircleContact(param1,param2);
      }
      
      public static function Destroy(param1:b2Contact, param2:*) : void
      {
      }
      
      override public function Evaluate(param1:b2ContactListener) : void
      {
         var _loc2_:b2Vec2 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2ManifoldPoint = null;
         var _loc5_:b2ManifoldPoint = null;
         var _loc6_:b2Body = m_shape1.m_body;
         var _loc7_:b2Body = m_shape2.m_body;
         this.m0.Set(this.m_manifold);
         b2Collision.b2CollideCircles(this.m_manifold,m_shape1 as b2CircleShape,_loc6_.m_xf,m_shape2 as b2CircleShape,_loc7_.m_xf);
         var _loc8_:b2ContactPoint = s_evalCP;
         _loc8_.shape1 = m_shape1;
         _loc8_.shape2 = m_shape2;
         _loc8_.friction = m_friction;
         _loc8_.restitution = m_restitution;
         if(this.m_manifold.pointCount > 0)
         {
            m_manifoldCount = 1;
            _loc5_ = this.m_manifold.points[0];
            if(this.m0.pointCount == 0)
            {
               _loc5_.normalImpulse = 0;
               _loc5_.tangentImpulse = 0;
               if(param1)
               {
                  _loc8_.position = _loc6_.GetWorldPoint(_loc5_.localPoint1);
                  _loc2_ = _loc6_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint1);
                  _loc3_ = _loc7_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint2);
                  _loc8_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
                  _loc8_.normal.SetV(this.m_manifold.normal);
                  _loc8_.separation = _loc5_.separation;
                  _loc8_.id.key = _loc5_.id._key;
                  param1.Add(_loc8_);
               }
            }
            else
            {
               _loc4_ = this.m0.points[0];
               _loc5_.normalImpulse = _loc4_.normalImpulse;
               _loc5_.tangentImpulse = _loc4_.tangentImpulse;
               if(param1)
               {
                  _loc8_.position = _loc6_.GetWorldPoint(_loc5_.localPoint1);
                  _loc2_ = _loc6_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint1);
                  _loc3_ = _loc7_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint2);
                  _loc8_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
                  _loc8_.normal.SetV(this.m_manifold.normal);
                  _loc8_.separation = _loc5_.separation;
                  _loc8_.id.key = _loc5_.id._key;
                  param1.Persist(_loc8_);
               }
            }
         }
         else
         {
            m_manifoldCount = 0;
            if(this.m0.pointCount > 0 && Boolean(param1))
            {
               _loc4_ = this.m0.points[0];
               _loc8_.position = _loc6_.GetWorldPoint(_loc4_.localPoint1);
               _loc2_ = _loc6_.GetLinearVelocityFromLocalPoint(_loc4_.localPoint1);
               _loc3_ = _loc7_.GetLinearVelocityFromLocalPoint(_loc4_.localPoint2);
               _loc8_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
               _loc8_.normal.SetV(this.m0.normal);
               _loc8_.separation = _loc4_.separation;
               _loc8_.id.key = _loc4_.id._key;
               param1.Remove(_loc8_);
            }
         }
      }
      
      override public function GetManifolds() : Array
      {
         return this.m_manifolds;
      }
   }
}

